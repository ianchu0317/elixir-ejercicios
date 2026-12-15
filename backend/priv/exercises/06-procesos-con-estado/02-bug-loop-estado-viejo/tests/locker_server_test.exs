defmodule LockerServerTest do
  use ExUnit.Case

  test "persiste el casillero tomado entre llamadas y permite liberarlo" do
    srv = LockerServer.start([101, 102])

    assert LockerServer.take(srv, 101) == :ok
    assert LockerServer.take(srv, 101) == {:error, :already_taken}
    assert LockerServer.free_count(srv) == 1

    assert LockerServer.release(srv, 101) == :ok
    assert LockerServer.free_count(srv) == 2
    assert LockerServer.take(srv, 101) == :ok
  end
end
