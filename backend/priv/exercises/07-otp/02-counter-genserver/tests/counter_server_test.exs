defmodule CounterServerTest do
  use ExUnit.Case

  test "incrementa, valida underflow en decrement y resetea por cast" do
    {:ok, srv} = CounterServer.start_link(5)
    assert CounterServer.value(srv) == 5
    assert CounterServer.increment(srv, 3) == 8

    assert CounterServer.decrement(srv, 10) == {:error, :underflow}
    assert CounterServer.value(srv) == 8

    assert CounterServer.decrement(srv, 6) == {:ok, 2}
    assert CounterServer.reset(srv) == :ok
    assert CounterServer.value(srv) == 0
  end
end
