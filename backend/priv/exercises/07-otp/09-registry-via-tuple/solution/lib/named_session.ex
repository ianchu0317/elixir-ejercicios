defmodule NamedSession do
  use GenServer

  def via(registry, session_id) do
    {:via, Registry, {registry, session_id}}
  end

  def start_link(registry, session_id, initial_data \\ %{}) do
    GenServer.start_link(__MODULE__, initial_data, name: via(registry, session_id))
  end

  def lookup(registry, session_id) do
    case Registry.lookup(registry, session_id) do
      [{pid, _}] -> {:ok, pid}
      [] -> :error
    end
  end

  def put_value(registry, session_id, key, val) do
    GenServer.call(via(registry, session_id), {:put, key, val})
  end

  def get_value(registry, session_id, key) do
    GenServer.call(via(registry, session_id), {:get, key})
  end

  @impl true
  def init(data) when is_map(data), do: {:ok, data}

  @impl true
  def handle_call({:put, k, v}, _from, data), do: {:reply, :ok, Map.put(data, k, v)}
  def handle_call({:get, k}, _from, data), do: {:reply, Map.get(data, k), data}
end
