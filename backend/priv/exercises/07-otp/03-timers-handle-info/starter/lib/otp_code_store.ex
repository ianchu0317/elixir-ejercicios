defmodule OtpCodeStore do
  use GenServer

  def start_link, do: GenServer.start_link(__MODULE__, %{})
  def put(srv, user, code, ttl_ms), do: GenServer.call(srv, {:put, user, code, ttl_ms})
  def verify(srv, user, code), do: GenServer.call(srv, {:verify, user, code})

  @impl true
  def init(state), do: {:ok, state}

  @impl true
  def handle_call({:put, _user, _code, _ttl_ms}, _from, state) do
    {:reply, :todo, state}
  end

  def handle_call({:verify, _user, _code}, _from, state) do
    {:reply, {:error, :invalid}, state}
  end

  @impl true
  def handle_info({:expire, _user, _ref}, state) do
    {:noreply, state}
  end
end
