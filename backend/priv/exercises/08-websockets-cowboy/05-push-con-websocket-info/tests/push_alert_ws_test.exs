defmodule PushAlertWsTest do
  use ExUnit.Case

  setup do
    {:ok, _} = Application.ensure_all_started(:gun)
    port = DojoTest.Net.free_port()
    ref = :"push_ws_#{System.unique_integer([:positive])}"
    assert {:ok, _} = PushAlertWs.start(ref, port, self())
    on_exit(fn -> PushAlertWs.stop(ref) end)
    {:ok, port: port}
  end

  test "empuja alertas desde Elixir hacia el cliente WS y cierra ordenadamente con kick", %{port: port} do
    {:ok, conn} = :gun.open(~c"127.0.0.1", port)
    on_exit(fn -> :gun.close(conn) end)
    {:ok, :http} = :gun.await_up(conn, 1_000)
    stream = :gun.ws_upgrade(conn, "/ws")
    assert_receive {:gun_upgrade, ^conn, ^stream, ["websocket"], _}, 1_000

    assert_receive {:ws_connected, ws_pid}, 500
    assert is_pid(ws_pid)

    PushAlertWs.push(ws_pid, "Tu turno en la fila")
    assert_receive {:gun_ws, ^conn, ^stream, {:text, msg}}, 500
    assert Jason.decode!(msg) == %{"type" => "alert", "payload" => "Tu turno en la fila"}

    PushAlertWs.kick(ws_pid)
    assert_receive {:gun_ws, ^conn, ^stream, {:text, bye}}, 500
    assert Jason.decode!(bye) == %{"type" => "bye"}
    assert_receive {:gun_ws, ^conn, ^stream, :close}, 500
  end
end
