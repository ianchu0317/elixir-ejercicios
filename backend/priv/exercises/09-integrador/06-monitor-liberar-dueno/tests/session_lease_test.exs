defmodule SessionLeaseTest do
  use ExUnit.Case

  test "restituye automáticamente los cupos cuando crashea el proceso dueño" do
    {:ok, srv} = SessionLease.start_link(10)
    parent = self()

    client =
      spawn(fn ->
        assert SessionLease.acquire(srv, 6) == :ok
        send(parent, :acquired)
        receive do :die -> exit(:connection_lost) end
      end)

    assert_receive :acquired, 300
    assert SessionLease.available(srv) == 4

    ref = Process.monitor(client)
    send(client, :die)
    assert_receive {:DOWN, ^ref, :process, ^client, :connection_lost}, 300
    Process.sleep(25)

    assert SessionLease.available(srv) == 10
  end

  test "permite release manual y rechaza doble acquire del mismo proceso" do
    {:ok, srv} = SessionLease.start_link(5)
    assert SessionLease.release(srv) == {:error, :no_lease}
    assert SessionLease.acquire(srv, 3) == :ok
    assert SessionLease.acquire(srv, 1) == {:error, :already_holding}
    assert SessionLease.available(srv) == 2
    assert SessionLease.release(srv) == :ok
    assert SessionLease.available(srv) == 5
  end
end
