defmodule WsLifecycleDemo do
  defmodule Handler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, _opts), do: {:cowboy_websocket, req, 0}

    @impl true
    def websocket_init(hits), do: {[{:text, "ready:#{hits}"}], hits}

    @impl true
    def websocket_handle({:text, "inc"}, hits) do
      next = hits + 1
      {[{:text, "hits:#{next}"}], next}
    end

    @impl true
    def websocket_info(_msg, hits), do: {:ok, hits}
  end

  def run do
    {:ok, _} = Application.ensure_all_started(:cowboy)
    {:ok, _} = Application.ensure_all_started(:gun)

    port = DojoTest.Net.free_port()
    ref = :"ws_demo_#{System.unique_integer([:positive])}"
    dispatch = :cowboy_router.compile([{:_, [{"/ws", Handler, []}]}])
    {:ok, _} = :cowboy.start_clear(ref, [{:port, port}], %{env: %{dispatch: dispatch}})

    try do
      c1 = connect(port)
      c2 = connect(port)

      IO.inspect(recv_text(c1))
      :gun.ws_send(c1.conn, c1.stream, {:text, "inc"})
      IO.inspect(recv_text(c1))
      :gun.ws_send(c1.conn, c1.stream, {:text, "inc"})
      IO.inspect(recv_text(c1))

      _welcome_c2 = recv_text(c2)
      :gun.ws_send(c2.conn, c2.stream, {:text, "inc"})
      IO.inspect(recv_text(c2))

      :gun.close(c1.conn)
      :gun.close(c2.conn)
    after
      :cowboy.stop_listener(ref)
    end
  end

  defp connect(port) do
    {:ok, conn} = :gun.open(~c"127.0.0.1", port)
    {:ok, :http} = :gun.await_up(conn, 1_000)
    stream = :gun.ws_upgrade(conn, "/ws")
    receive do {:gun_upgrade, ^conn, ^stream, ["websocket"], _} -> %{conn: conn, stream: stream} end
  end

  defp recv_text(%{conn: conn, stream: stream}) do
    receive do
      {:gun_ws, ^conn, ^stream, {:text, text}} -> text
    after
      1_000 -> raise "timeout ws"
    end
  end
end
