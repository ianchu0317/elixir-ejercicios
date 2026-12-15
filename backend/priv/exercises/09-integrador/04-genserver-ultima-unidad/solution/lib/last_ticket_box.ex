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
  def handle_call(:snapshot, _from, state), do: {:reply, state, state}

  def handle_call({:buy, user, qty}, _from, %{available: avail, buyers: buyers} = state) do
    cond do
      Map.has_key?(buyers, user) ->
        {:reply, {:error, :duplicate_buyer}, state}

      avail < qty ->
        {:reply, {:error, :sold_out}, state}

      true ->
        rem_stock = avail - qty
        next = %{state | available: rem_stock, buyers: Map.put(buyers, user, qty)}
        {:reply, {:ok, rem_stock}, next}
    end
  end
end
