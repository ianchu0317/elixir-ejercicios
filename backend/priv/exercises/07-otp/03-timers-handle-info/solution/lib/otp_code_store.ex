defmodule OtpCodeStore do
  use GenServer

  def start_link, do: GenServer.start_link(__MODULE__, %{})
  def put(srv, user, code, ttl_ms), do: GenServer.call(srv, {:put, user, code, ttl_ms})
  def verify(srv, user, code), do: GenServer.call(srv, {:verify, user, code})

  @impl true
  def init(state), do: {:ok, state}

  @impl true
  def handle_call({:put, user, code, ttl_ms}, _from, state) do
    ref = make_ref()
    Process.send_after(self(), {:expire, user, ref}, ttl_ms)
    {:reply, :ok, Map.put(state, user, {code, ref})}
  end

  def handle_call({:verify, user, code}, _from, state) do
    case Map.get(state, user) do
      {^code, _ref} -> {:reply, :ok, Map.delete(state, user)}
      _ -> {:reply, {:error, :invalid}, state}
    end
  end

  @impl true
  def handle_info({:expire, user, ref}, state) do
    case Map.get(state, user) do
      {_code, ^ref} -> {:noreply, Map.delete(state, user)}
      _ -> {:noreply, state}
    end
  end
end
