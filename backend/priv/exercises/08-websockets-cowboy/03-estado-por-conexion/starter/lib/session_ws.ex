defmodule SessionWs do
  defmodule Handler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, _opts) do
      # Leer :username con :cowboy_req.binding(:username, req) y hacer upgrade
      {:cowboy_websocket, req, %{username: "anon", notes: []}}
    end

    @impl true
    def websocket_init(state) do
      # Enviar saludo inicial "hello:<username>"
      {:ok, state}
    end

    @impl true
    def websocket_handle({:text, _msg}, state) do
      # Manejar "add:<nota>" y "list"
      {:ok, state}
    end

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
