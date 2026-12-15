defmodule PingWsServerTest do
  use ExUnit.Case

  setup do
    {:ok, _} = Application.ensure_all_started(:gun)
    port = DojoTest.Net.free_port()
    ref = :"ping_ws_#{System.unique_integer([:positive])}"
    assert {:ok, _} = PingWsServer.start(ref, port)
    on_exit(fn -> PingWsServer.stop(ref) end)
    {:ok, port: port}
  end

  test "acepta upgrade en /ws, responde ping y echo, e ignora comandos desconocidos", %{port: port} do
    {:ok, conn} = :gun.open(~c"127.0.0.1", port)
    on_exit(fn -> :gun.close(conn) end)
    {:ok, :http} = :gun.await_up(conn, 1_000)

    stream = :gun.ws_upgrade(conn, "/ws")
    assert_receive {:gun_upgrade, ^conn, ^stream, ["websocket"], _}, 1_000

    :gun.ws_send(conn, stream, {:text, "ping"})
    assert_receive {:gun_ws, ^conn, ^stream, {:text, "pong"}}, 500

    :gun.ws_send(conn, stream, {:text, "ruido_ignorado"})
    refute_receive {:gun_ws, ^conn, ^stream, _}, 60

    :gun.ws_send(conn, stream, {:text, "echo:hola fiuba"})
    assert_receive {:gun_ws, ^conn, ^stream, {:text, "HOLA FIUBA"}}, 500
  end
end
