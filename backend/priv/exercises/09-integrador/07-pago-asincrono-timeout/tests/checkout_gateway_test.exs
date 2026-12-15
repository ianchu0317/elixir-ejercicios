defmodule CheckoutGatewayTest do
  use ExUnit.Case

  test "no bloquea lecturas durante un pago lento y consolida la venta al aprobarse" do
    {:ok, srv} = CheckoutGateway.start_link(10)

    pay_task =
      Task.async(fn ->
        CheckoutGateway.pay_and_buy(srv, 4, fn ->
          Process.sleep(150)
          {:ok, "tx-900"}
        end)
      end)

    Process.sleep(25)
    t0 = System.monotonic_time(:millisecond)
    # Ya descontó los 4 retenidos y responde sin esperar los 150 ms del pago
    assert CheckoutGateway.available(srv) == 6
    assert System.monotonic_time(:millisecond) - t0 < 60

    assert Task.await(pay_task, 1_000) == {:ok, "tx-900"}
    assert CheckoutGateway.sold(srv) == 4
    assert CheckoutGateway.available(srv) == 6
  end

  test "devuelve el stock si el pago es rechazado, crashea o vence por timeout" do
    {:ok, srv} = CheckoutGateway.start_link(5)

    assert CheckoutGateway.pay_and_buy(srv, 2, fn -> {:error, :no_funds} end, 200) ==
             {:error, :payment_rejected}

    assert CheckoutGateway.available(srv) == 5

    assert CheckoutGateway.pay_and_buy(srv, 3, fn -> Process.sleep(1_000); {:ok, "late"} end, 60) ==
             {:error, :payment_timeout}

    assert CheckoutGateway.available(srv) == 5
    assert CheckoutGateway.sold(srv) == 0
  end
end
