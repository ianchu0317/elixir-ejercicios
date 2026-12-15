defmodule PingWsServer do
  defmodule Handler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, opts) do
      {:cowboy_websocket, req, opts}
    end

    @impl true
    def websocket_init(state), do: {:ok, state}

    @impl true
    def websocket_handle({:text, "ping"}, state) do
      {[{:text, "pong"}], state}
    end

    def websocket_handle({:text, "echo:" <> rest}, state) do
      {[{:text, String.upcase(rest)}], state}
    end

    def websocket_handle(_frame, state), do: {:ok, state}

    @impl true
    def websocket_info(_info, state), do: {:ok, state}
  end

  def start(listener_ref, port) do
    {:ok, _} = Application.ensure_all_started(:cowboy)
    dispatch = :cowboy_router.compile([{:_, [{"/ws", Handler, %{}}]}])
    :cowboy.start_clear(listener_ref, [{:port, port}], %{env: %{dispatch: dispatch}})
  end

  def stop(listener_ref), do: :cowboy.stop_listener(listener_ref)
end
