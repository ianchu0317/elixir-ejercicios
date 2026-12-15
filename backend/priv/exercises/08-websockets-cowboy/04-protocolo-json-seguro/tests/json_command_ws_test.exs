defmodule JsonCommandWsTest do
  use ExUnit.Case

  setup do
    {:ok, _} = Application.ensure_all_started(:gun)
    port = DojoTest.Net.free_port()
    ref = :"json_ws_#{System.unique_integer([:positive])}"
    {:ok, _} = JsonCommandWs.start(ref, port)
    on_exit(fn -> JsonCommandWs.stop(ref) end)
    {:ok, port: port}
  end

  test "mantiene abierta la misma conexión tras recibir JSON roto o comandos desconocidos", %{port: port} do
    {:ok, conn} = :gun.open(~c"127.0.0.1", port)
    on_exit(fn -> :gun.close(conn) end)
    {:ok, :http} = :gun.await_up(conn, 1_000)
    stream = :gun.ws_upgrade(conn, "/ws")
    assert_receive {:gun_upgrade, ^conn, ^stream, ["websocket"], _}, 1_000

    :gun.ws_send(conn, stream, {:text, "{no es json"})
    assert_receive {:gun_ws, ^conn, ^stream, {:text, err1}}, 500
    assert Jason.decode!(err1) == %{"type" => "error", "payload" => %{"reason" => "invalid_json"}}

    :gun.ws_send(conn, stream, {:text, Jason.encode!(%{type: "reboot", payload: %{}})})
    assert_receive {:gun_ws, ^conn, ^stream, {:text, err2}}, 500
    assert Jason.decode!(err2) == %{"type" => "error", "payload" => %{"reason" => "unknown_command"}}

    # La misma conexión sigue viva y resuelve un sum válido
    :gun.ws_send(conn, stream, {:text, Jason.encode!(%{type: "sum", payload: %{a: 15, b: 27}})})
    assert_receive {:gun_ws, ^conn, ^stream, {:text, ok}}, 500
    assert Jason.decode!(ok) == %{"type" => "sum_result", "payload" => %{"value" => 42}}
  end
end
