defmodule RoomCluster do
  use Supervisor

  defmodule Room do
    use GenServer

    def via(reg, room_id), do: {:via, Registry, {reg, room_id}}

    def start_link({reg, room_id, capacity}) do
      GenServer.start_link(__MODULE__, %{capacity: capacity, users: MapSet.new()}, name: via(reg, room_id))
    end

    @impl true
    def init(state), do: {:ok, state}

    @impl true
    def handle_call({:join, user}, _from, %{capacity: cap, users: users} = state) do
      cond do
        MapSet.member?(users, user) ->
          {:reply, :ok, state}

        MapSet.size(users) < cap ->
          {:reply, :ok, %{state | users: MapSet.put(users, user)}}

        true ->
          {:reply, {:error, :full}, state}
      end
    end

    def handle_call(:occupants, _from, state) do
      {:reply, MapSet.size(state.users), state}
    end
  end

  def start_link(opts) do
    Supervisor.start_link(__MODULE__, opts)
  end

  @impl true
  def init(opts) do
    reg = Keyword.fetch!(opts, :registry)
    sup = Keyword.fetch!(opts, :dyn_sup)

    children = [
      {Registry, keys: :unique, name: reg},
      {DynamicSupervisor, strategy: :one_for_one, name: sup}
    ]

    Supervisor.init(children, strategy: :one_for_all)
  end

  def ensure_room(sup_name, reg_name, room_id, capacity) do
    case DynamicSupervisor.start_child(sup_name, {Room, {reg_name, room_id, capacity}}) do
      {:ok, pid} -> {:ok, pid}
      {:error, {:already_started, pid}} -> {:ok, pid}
    end
  end

  def join(reg_name, room_id, user) do
    GenServer.call(Room.via(reg_name, room_id), {:join, user})
  end

  def occupants(reg_name, room_id) do
    GenServer.call(Room.via(reg_name, room_id), :occupants)
  end
end
