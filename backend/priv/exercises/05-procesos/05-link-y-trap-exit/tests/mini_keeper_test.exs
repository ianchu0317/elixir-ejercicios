defmodule MiniKeeperTest do
  use ExUnit.Case

  test "sobrevive al crash del worker linkeado y lo reinicia con nuevo PID" do
    worker_fun = fn ->
      receive do
        :crash -> exit(:kaboom)
        :quit -> :ok
      end
    end

    keeper = MiniKeeper.start(worker_fun)
    %{worker: w1, restarts: 0} = MiniKeeper.status(keeper)
    assert Process.alive?(w1)

    mref = Process.monitor(w1)
    send(w1, :crash)
    assert_receive {:DOWN, ^mref, :process, ^w1, :kaboom}, 300

    assert Process.alive?(keeper)
    %{worker: w2, restarts: 1} = MiniKeeper.status(keeper)
    assert is_pid(w2) and w2 != w1 and Process.alive?(w2)

    mref2 = Process.monitor(w2)
    send(w2, :quit)
    assert_receive {:DOWN, ^mref2, :process, ^w2, :normal}, 300
    assert %{worker: nil, restarts: 1} = MiniKeeper.status(keeper)
  end
end
