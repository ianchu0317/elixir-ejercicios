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
  def handle_call(:available, _from, s), do: {:reply, s.available, s}

  def handle_call({:acquire, qty}, {pid, _}, s) do
    cond do
      Map.has_key?(s.leases, pid) ->
        {:reply, {:error, :already_holding}, s}

      s.available < qty ->
        {:reply, {:error, :insufficient}, s}

      true ->
        mref = Process.monitor(pid)
        next = %{s | available: s.available - qty, leases: Map.put(s.leases, pid, {qty, mref})}
        {:reply, :ok, next}
    end
  end

  def handle_call(:release, {pid, _}, s) do
    case Map.pop(s.leases, pid) do
      {nil, _} ->
        {:reply, {:error, :no_lease}, s}

      {{qty, mref}, leases} ->
        Process.demonitor(mref, [:flush])
        {:reply, :ok, %{s | available: s.available + qty, leases: leases}}
    end
  end

  @impl true
  def handle_info({:DOWN, _mref, :process, pid, _reason}, s) do
    case Map.pop(s.leases, pid) do
      {nil, _} -> {:noreply, s}
      {{qty, _}, leases} -> {:noreply, %{s | available: s.available + qty, leases: leases}}
    end
  end
end
