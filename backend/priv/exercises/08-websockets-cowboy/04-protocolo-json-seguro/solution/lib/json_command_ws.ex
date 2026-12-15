defmodule JsonCommandWs do
  defmodule Handler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, opts), do: {:cowboy_websocket, req, opts}

    @impl true
    def websocket_init(state), do: {:ok, state}

    @impl true
    def websocket_handle({:text, raw}, state) do
      case Jason.decode(raw) do
        {:ok, %{"type" => "sum", "payload" => %{"a" => a, "b" => b}}}
        when is_number(a) and is_number(b) ->
          reply_json(%{type: "sum_result", payload: %{value: a + b}}, state)

        {:ok, %{}} ->
          reply_json(%{type: "error", payload: %{reason: "unknown_command"}}, state)

        _ ->
          reply_json(%{type: "error", payload: %{reason: "invalid_json"}}, state)
      end
    end

    def websocket_handle(_frame, state), do: {:ok, state}

    @impl true
    def websocket_info(_info, state), do: {:ok, state}

    defp reply_json(map, state), do: {[{:text, Jason.encode!(map)}], state}
  end

  def start(ref, port) do
    {:ok, _} = Application.ensure_all_started(:cowboy)
    dispatch = :cowboy_router.compile([{:_, [{"/ws", Handler, %{}}]}])
    :cowboy.start_clear(ref, [{:port, port}], %{env: %{dispatch: dispatch}})
  end

  def stop(ref), do: :cowboy.stop_listener(ref)
end
