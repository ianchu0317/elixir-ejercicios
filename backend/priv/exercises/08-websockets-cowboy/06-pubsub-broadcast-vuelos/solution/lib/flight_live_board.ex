defmodule FlightLiveBoard do
  defmodule Store do
    use GenServer

    def start_link({name, reg}) do
      GenServer.start_link(__MODULE__, %{flights: %{}, registry: reg}, name: name)
    end

    @impl true
    def init(state), do: {:ok, state}

    @impl true
    def handle_call({:update, code, status}, _from, state) do
      Registry.dispatch(state.registry, code, fn entries ->
        for {pid, _} <- entries, do: send(pid, {:flight_updated, code, status})
      end)

      {:reply, :ok, %{state | flights: Map.put(state.flights, code, status)}}
    end

    def handle_call({:get, code}, _from, state) do
      {:reply, Map.fetch(state.flights, code), state}
    end
  end

  defmodule WsHandler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, reg) do
      code = :cowboy_req.binding(:code, req)
      {:cowboy_websocket, req, %{reg: reg, code: code}}
    end

    @impl true
    def websocket_init(state) do
      {:ok, _} = Registry.register(state.reg, state.code, nil)
      {:ok, state}
    end

    @impl true
    def websocket_handle(_frame, state), do: {:ok, state}

    @impl true
    def websocket_info({:flight_updated, code, status}, state) do
      json = Jason.encode!(%{type: "flight_updated", payload: %{code: code, status: status}})
      {[{:text, json}], state}
    end

    def websocket_info(_other, state), do: {:ok, state}
  end

  def start_link(opts) do
    {:ok, _} = Application.ensure_all_started(:cowboy)
    port = Keyword.fetch!(opts, :port)
    ref = Keyword.fetch!(opts, :listener)
    reg = Keyword.fetch!(opts, :registry)
    board = Keyword.fetch!(opts, :board)

    children = [
      {Registry, keys: :duplicate, name: reg},
      {Store, {board, reg}}
    ]

    {:ok, sup} = Supervisor.start_link(children, strategy: :one_for_one)
    dispatch = :cowboy_router.compile([{:_, [{"/ws/flights/:code", WsHandler, reg}]}])
    {:ok, _} = :cowboy.start_clear(ref, [{:port, port}], %{env: %{dispatch: dispatch}})
    {:ok, sup}
  end

  def stop(listener_ref), do: :cowboy.stop_listener(listener_ref)

  def update_flight(board_name, code, new_status) do
    GenServer.call(board_name, {:update, code, new_status})
  end

  def get_status(board_name, code) do
    GenServer.call(board_name, {:get, code})
  end
end
