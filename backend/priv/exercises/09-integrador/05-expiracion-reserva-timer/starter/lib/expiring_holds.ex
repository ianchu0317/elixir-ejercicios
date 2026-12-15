defmodule ExpiringHolds do
  use GenServer

  def start_link(initial_stock) do
    GenServer.start_link(__MODULE__, initial_stock)
  end

  def reserve(srv, qty, ttl_ms), do: GenServer.call(srv, {:reserve, qty, ttl_ms})
  def confirm(srv, hold_id), do: GenServer.call(srv, {:confirm, hold_id})
  def counts(srv), do: GenServer.call(srv, :counts)

  @impl true
  def init(stock) do
    {:ok, %{available: stock, reserved: 0, sold: 0, next_id: 1, holds: %{}}}
  end

  @impl true
  def handle_call(_msg, _from, state) do
    {:reply, :todo, state}
  end
end
