defmodule PushAlertWs do
  defmodule Handler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, notify_pid), do: {:cowboy_websocket, req, notify_pid}

    @impl true
    def websocket_init(notify_pid) do
      send(notify_pid, {:ws_connected, self()})
      {:ok, notify_pid}
    end

    @impl true
    def websocket_handle(_frame, state), do: {:ok, state}

    @impl true
    def websocket_info({:push_alert, text}, state) do
      json = Jason.encode!(%{type: "alert", payload: text})
      {[{:text, json}], state}
    end

    def websocket_info(:kick, state) do
      json = Jason.encode!(%{type: "bye"})
      {[{:text, json}, :close], state}
    end

    def websocket_info(_other, state), do: {:ok, state}
  end

  def start(ref, port, notify_pid) do
    {:ok, _} = Application.ensure_all_started(:cowboy)
    dispatch = :cowboy_router.compile([{:_, [{"/ws", Handler, notify_pid}]}])
    :cowboy.start_clear(ref, [{:port, port}], %{env: %{dispatch: dispatch}})
  end

  def stop(ref), do: :cowboy.stop_listener(ref)

  def push(ws_pid, alert_text) do
    send(ws_pid, {:push_alert, alert_text})
    :ok
  end

  def kick(ws_pid) do
    send(ws_pid, :kick)
    :ok
  end
end
