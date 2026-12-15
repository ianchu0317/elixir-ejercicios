defmodule SessionWsTest do
  use ExUnit.Case

  setup do
    {:ok, _} = Application.ensure_all_started(:gun)
    port = DojoTest.Net.free_port()
    ref = :"sess_ws_#{System.unique_integer([:positive])}"
    {:ok, _} = SessionWs.start(ref, port)
    on_exit(fn -> SessionWs.stop(ref) end)
    {:ok, port: port}
  end

  test "extrae :username del path y mantiene notas aisladas por conexión", %{port: port} do
    {:ok, c1} = :gun.open(~c"127.0.0.1", port)
    {:ok, c2} = :gun.open(~c"127.0.0.1", port)
    on_exit(fn -> :gun.close(c1); :gun.close(c2) end)

    {:ok, :http} = :gun.await_up(c1, 1_000)
    {:ok, :http} = :gun.await_up(c2, 1_000)

    s1 = :gun.ws_upgrade(c1, "/ws/users/mora")
    s2 = :gun.ws_upgrade(c2, "/ws/users/teo")
    assert_receive {:gun_upgrade, ^c1, ^s1, ["websocket"], _}, 1_000
    assert_receive {:gun_upgrade, ^c2, ^s2, ["websocket"], _}, 1_000

    assert_receive {:gun_ws, ^c1, ^s1, {:text, "hello:mora"}}, 500
    assert_receive {:gun_ws, ^c2, ^s2, {:text, "hello:teo"}}, 500

    :gun.ws_send(c1, s1, {:text, "add:platea"})
    assert_receive {:gun_ws, ^c1, ^s1, {:text, "saved:1"}}, 500
    :gun.ws_send(c1, s1, {:text, "add:campo"})
    assert_receive {:gun_ws, ^c1, ^s1, {:text, "saved:2"}}, 500

    :gun.ws_send(c1, s1, {:text, "list"})
    assert_receive {:gun_ws, ^c1, ^s1, {:text, "platea,campo"}}, 500

    :gun.ws_send(c2, s2, {:text, "list"})
    assert_receive {:gun_ws, ^c2, ^s2, {:text, ""}}, 500
  end
end
