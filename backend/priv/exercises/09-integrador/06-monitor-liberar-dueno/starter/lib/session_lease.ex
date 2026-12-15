defmodule SessionLease do
  use GenServer

  def start_link(capacity), do: GenServer.start_link(__MODULE__, capacity)
  def acquire(srv, qty), do: GenServer.call(srv, {:acquire, qty})
  def release(srv), do: GenServer.call(srv, :release)
  def available(srv), do: GenServer.call(srv, :available)

  @impl true
  def init(capacity) do
    {:ok, %{available: capacity, leases: %{}}}
  end

  @impl true
  def handle_call(_msg, _from, state), do: {:reply, :todo, state}
end
