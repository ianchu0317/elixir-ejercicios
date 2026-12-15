defmodule SafeClientTest do
  use ExUnit.Case

  test "devuelve {:ok, reply} cuando el servidor contesta" do
    srv =
      spawn(fn ->
        receive do
          {:hello, caller, ref} -> send(caller, {ref, :world})
        end
      end)

    assert SafeClient.call(srv, :hello, 500) == {:ok, :world}
    refute_receive {:DOWN, _, _, _, _}, 30
  end

  test "detecta servidor muerto al instante sin esperar el timeout largo" do
    dead = spawn(fn -> :ok end)
    Process.sleep(20)

    t0 = System.monotonic_time(:millisecond)
    assert SafeClient.call(dead, :hello, 2_000) == {:error, :server_down}
    assert System.monotonic_time(:millisecond) - t0 < 150
  end

  test "devuelve {:error, :timeout} si el servidor sigue vivo pero no contesta" do
    hung = spawn(fn -> Process.sleep(5_000) end)
    assert SafeClient.call(hung, :hello, 60) == {:error, :timeout}
    Process.exit(hung, :kill)
    refute_receive {:DOWN, _, _, _, _}, 30
  end
end
