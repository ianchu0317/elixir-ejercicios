defmodule SessionWs do
  defmodule Handler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, _opts) do
      username = :cowboy_req.binding(:username, req)
      {:cowboy_websocket, req, %{username: username, notes: []}}
    end

    @impl true
    def websocket_init(state) do
      {[{:text, "hello:#{state.username}"}], state}
    end

    @impl true
    def websocket_handle({:text, "add:" <> note}, state) do
      next_notes = state.notes ++ [note]
      {[{:text, "saved:#{length(next_notes)}"}], %{state | notes: next_notes}}
    end

    def websocket_handle({:text, "list"}, state) do
      {[{:text, Enum.join(state.notes, ",")}], state}
    end

    def websocket_handle(_frame, state), do: {:ok, state}

    @impl true
    def websocket_info(_info, state), do: {:ok, state}
  end

  def start(ref, port) do
    {:ok, _} = Application.ensure_all_started(:cowboy)
    dispatch = :cowboy_router.compile([{:_, [{"/ws/users/:username", Handler, []}]}])
    :cowboy.start_clear(ref, [{:port, port}], %{env: %{dispatch: dispatch}})
  end

  def stop(ref), do: :cowboy.stop_listener(ref)
end
