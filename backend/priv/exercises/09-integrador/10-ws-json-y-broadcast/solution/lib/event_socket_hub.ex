defmodule EventSocketHub do
  defmodule Handler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, reg), do: {:cowboy_websocket, req, %{reg: reg}}

    @impl true
    def websocket_init(state), do: {:ok, state}

    @impl true
    def websocket_handle({:text, raw}, state) do
      case Jason.decode(raw) do
        {:ok, %{"type" => "subscribe", "payload" => %{"event_id" => event_id}}}
        when is_binary(event_id) ->
          {:ok, _} = Registry.register(state.reg, event_id, nil)
          reply(%{type: "subscribed", payload: %{event_id: event_id}}, state)

        {:ok, %{"type" => "ping", "payload" => payload}} ->
          reply(%{type: "pong", payload: payload}, state)

        _ ->
          reply(%{type: "error", payload: %{reason: "bad_json"}}, state)
      end
    end

    def websocket_handle(_frame, state), do: {:ok, state}

    @impl true
    def websocket_info({:stock_changed, event_id, available}, state) do
      reply(%{type: "stock_changed", payload: %{event_id: event_id, available: available}}, state)
    end

    def websocket_info(_other, state), do: {:ok, state}

    defp reply(map, state), do: {[{:text, Jason.encode!(map)}], state}
  end

  def start_link(opts) do
    {:ok, _} = Application.ensure_all_started(:cowboy)
    port = Keyword.fetch!(opts, :port)
    ref = Keyword.fetch!(opts, :listener)
    reg = Keyword.fetch!(opts, :registry)

    {:ok, sup} = Supervisor.start_link([{Registry, keys: :duplicate, name: reg}], strategy: :one_for_one)
    dispatch = :cowboy_router.compile([{:_, [{"/ws", Handler, reg}]}])
    {:ok, _} = :cowboy.start_clear(ref, [{:port, port}], %{env: %{dispatch: dispatch}})
    {:ok, sup}
  end

  def stop(listener_ref), do: :cowboy.stop_listener(listener_ref)

  def broadcast_stock(reg_name, event_id, available) do
    Registry.dispatch(reg_name, event_id, fn entries ->
      for {pid, _} <- entries, do: send(pid, {:stock_changed, event_id, available})
    end)
  end
end
