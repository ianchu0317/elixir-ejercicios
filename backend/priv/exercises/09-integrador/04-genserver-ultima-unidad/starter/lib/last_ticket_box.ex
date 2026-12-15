defmodule LastTicketBox do
  use GenServer

  def start_link(stock) when is_integer(stock) and stock >= 0 do
    GenServer.start_link(__MODULE__, stock)
  end

  def buy(srv, user, qty \\ 1) when qty > 0 do
    GenServer.call(srv, {:buy, user, qty})
  end

  def snapshot(srv) do
    GenServer.call(srv, :snapshot)
  end

  @impl true
  def init(stock) do
    {:ok, %{available: stock, buyers: %{}}}
  end

  @impl true
  def handle_call(_msg, _from, state) do
    {:reply, :todo, state}
  end
end
