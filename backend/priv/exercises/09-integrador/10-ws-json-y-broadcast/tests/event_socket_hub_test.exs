defmodule EventSocketHubTest do
  use ExUnit.Case

  setup do
    {:ok, _} = Application.ensure_all_started(:gun)
    id = System.unique_integer([:positive])
    port = DojoTest.Net.free_port()
    listener = :"hub_listener_#{id}"
    reg = :"hub_reg_#{id}"

    {:ok, sup} = EventSocketHub.start_link(port: port, listener: listener, registry: reg)

    on_exit(fn ->
      EventSocketHub.stop(listener)
      if Process.alive?(sup), do: Supervisor.stop(sup)
    end)

    {:ok, port: port, reg: reg}
  end

  test "suscribe por JSON, contesta ping y recibe broadcast por websocket_info", %{port: port, reg: reg} do
    c1 = open_ws(port)
    c2 = open_ws(port)
    on_exit(fn -> :gun.close(c1.conn); :gun.close(c2.conn) end)

    send_json(c1, %{type: "ping", payload: %{seq: 1}})
    assert recv_json(c1) == %{"type" => "pong", "payload" => %{"seq" => 1}}

    send_json(c1, %{type: "subscribe", payload: %{event_id: "recital-1"}})
    assert recv_json(c1) == %{"type" => "subscribed", "payload" => %{"event_id" => "recital-1"}}

    send_json(c2, %{type: "subscribe", payload: %{event_id: "otro-evento"}})
    assert recv_json(c2) == %{"type" => "subscribed", "payload" => %{"event_id" => "otro-evento"}}

    EventSocketHub.broadcast_stock(reg, "recital-1", 42)

    assert recv_json(c1) == %{
             "type" => "stock_changed",
             "payload" => %{"event_id" => "recital-1", "available" => 42}
           }

    {c2_conn, c2_stream} = {c2.conn, c2.stream}
    refute_receive {:gun_ws, ^c2_conn, ^c2_stream, _}, 60
  end

  defp open_ws(port) do
    {:ok, conn} = :gun.open(~c"127.0.0.1", port)
    {:ok, :http} = :gun.await_up(conn, 1_000)
    stream = :gun.ws_upgrade(conn, "/ws")
    assert_receive {:gun_upgrade, ^conn, ^stream, ["websocket"], _}, 1_000
    %{conn: conn, stream: stream}
  end

  defp send_json(%{conn: conn, stream: stream}, map) do
    :gun.ws_send(conn, stream, {:text, Jason.encode!(map)})
  end

  defp recv_json(%{conn: conn, stream: stream}) do
    assert_receive {:gun_ws, ^conn, ^stream, {:text, raw}}, 500
    Jason.decode!(raw)
  end
end
