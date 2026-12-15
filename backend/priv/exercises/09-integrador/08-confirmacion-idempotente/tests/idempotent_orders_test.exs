defmodule IdempotentOrdersTest do
  use ExUnit.Case

  test "confirmar dos o más veces la misma reserva devuelve el mismo recibo sin duplicar sold" do
    {:ok, srv} = IdempotentOrders.start_link(10)
    assert {:ok, res_id} = IdempotentOrders.reserve(srv, "ana", 3)
    assert IdempotentOrders.stats(srv) == %{available: 7, reserved: 3, sold: 0}

    assert {:ok, r1} = IdempotentOrders.confirm(srv, res_id)
    assert {:ok, r2} = IdempotentOrders.confirm(srv, res_id)
    assert {:ok, r3} = IdempotentOrders.confirm(srv, res_id)

    assert r1 == r2 and r2 == r3
    assert IdempotentOrders.stats(srv) == %{available: 7, reserved: 0, sold: 3}
    assert IdempotentOrders.confirm(srv, "inexistente") == {:error, :not_found}
  end
end
