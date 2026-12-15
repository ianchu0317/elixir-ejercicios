defmodule PingServerTest do
  use ExUnit.Case

  test "responde múltiples pings contando cuántos atendió y frena con :stop" do
    pid = PingServer.start()
    assert Process.alive?(pid)

    send(pid, {:ping, self(), :a})
    assert_receive {:pong, :a, 1}, 200

    send(pid, {:ping, self(), :b})
    assert_receive {:pong, :b, 2}, 200

    ref = Process.monitor(pid)
    send(pid, {:stop, self()})
    assert_receive :stopped, 200
    assert_receive {:DOWN, ^ref, :process, ^pid, :normal}, 200
  end
end
