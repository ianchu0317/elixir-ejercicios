defmodule JsonCommandWs do
  defmodule Handler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, opts), do: {:cowboy_websocket, req, opts}

    @impl true
    def websocket_init(state), do: {:ok, state}

    @impl true
    def websocket_handle({:text, raw}, state) do
      msg = Jason.decode!(raw)

      case msg do
        %{"type" => "sum", "payload" => %{"a" => a, "b" => b}} ->
          reply = Jason.encode!(%{type: "sum_result", payload: %{value: a + b}})
          {[{:text, reply}], state}
      end
    end

    @impl true
    def websocket_info(_info, state), do: {:ok, state}
  end

  def start(ref, port) do
    {:ok, _} = Application.ensure_all_started(:cowboy)
    dispatch = :cowboy_router.compile([{:_, [{"/ws", Handler, %{}}]}])
    :cowboy.start_clear(ref, [{:port, port}], %{env: %{dispatch: dispatch}})
  end

  def stop(ref), do: :cowboy.stop_listener(ref)
end
