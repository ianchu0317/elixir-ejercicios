defmodule FlightLiveBoardTest do
  use ExUnit.Case

  setup do
    {:ok, _} = Application.ensure_all_started(:gun)
    id = System.unique_integer([:positive])
    port = DojoTest.Net.free_port()
    listener = :"flight_listener_#{id}"
    reg = :"flight_reg_#{id}"
    board = :"flight_board_#{id}"

    {:ok, sup} =
      FlightLiveBoard.start_link(port: port, listener: listener, registry: reg, board: board)

    on_exit(fn ->
      FlightLiveBoard.stop(listener)
      if Process.alive?(sup), do: Supervisor.stop(sup)
    end)

    {:ok, port: port, board: board, reg: reg}
  end

  test "notifica en tiempo real a todos los clientes del vuelo actualizado sin filtrar a otros vuelos",
       %{port: port, board: board, reg: reg} do
    c1 = connect_ws(port, "/ws/flights/AR100")
    c2 = connect_ws(port, "/ws/flights/AR100")
    c_other = connect_ws(port, "/ws/flights/LA999")
    on_exit(fn -> Enum.each([c1, c2, c_other], &:gun.close(&1.conn)) end)

    # Esperamos que los procesos WS hayan corrido websocket_init
    Process.sleep(30)
    assert length(Registry.lookup(reg, "AR100")) == 2

    assert FlightLiveBoard.update_flight(board, "AR100", "boarding") == :ok
    assert FlightLiveBoard.get_status(board, "AR100") == {:ok, "boarding"}

    expected = %{"type" => "flight_updated", "payload" => %{"code" => "AR100", "status" => "boarding"}}
    assert recv_json(c1) == expected
    assert recv_json(c2) == expected

    # El cliente suscripto a LA999 no debe recibir eventos de AR100
    {conn_o, stream_o} = {c_other.conn, c_other.stream}
    refute_receive {:gun_ws, ^conn_o, ^stream_o, _}, 60

    # Al desconectarse c1, Registry limpia su suscripción automáticamente
    :gun.close(c1.conn)
    Process.sleep(30)
    assert length(Registry.lookup(reg, "AR100")) == 1
  end

  defp connect_ws(port, path) do
    {:ok, conn} = :gun.open(~c"127.0.0.1", port)
    {:ok, :http} = :gun.await_up(conn, 1_000)
    stream = :gun.ws_upgrade(conn, path)
    assert_receive {:gun_upgrade, ^conn, ^stream, ["websocket"], _}, 1_000
    %{conn: conn, stream: stream}
  end

  defp recv_json(%{conn: conn, stream: stream}) do
    assert_receive {:gun_ws, ^conn, ^stream, {:text, raw}}, 500
    Jason.decode!(raw)
  end
end
