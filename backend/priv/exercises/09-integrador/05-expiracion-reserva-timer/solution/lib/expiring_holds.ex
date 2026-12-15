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
  def handle_call(:counts, _from, s) do
    {:reply, %{available: s.available, reserved: s.reserved, sold: s.sold}, s}
  end

  def handle_call({:reserve, qty, _ttl}, _from, %{available: avail} = s) when avail < qty do
    {:reply, {:error, :insufficient}, s}
  end

  def handle_call({:reserve, qty, ttl_ms}, _from, s) do
    id = s.next_id
    tref = Process.send_after(self(), {:expire, id}, ttl_ms)
    hold = %{qty: qty, status: :pending, timer_ref: tref}

    next = %{
      s
      | available: s.available - qty,
        reserved: s.reserved + qty,
        next_id: id + 1,
        holds: Map.put(s.holds, id, hold)
    }

    {:reply, {:ok, id}, next}
  end

  def handle_call({:confirm, id}, _from, s) do
    case Map.get(s.holds, id) do
      nil ->
        {:reply, {:error, :not_found}, s}

      %{status: :expired} ->
        {:reply, {:error, :expired}, s}

      %{status: :pending, qty: qty, timer_ref: tref} = hold ->
        Process.cancel_timer(tref)

        next = %{
          s
          | reserved: s.reserved - qty,
            sold: s.sold + qty,
            holds: Map.put(s.holds, id, %{hold | status: :confirmed})
        }

        {:reply, :ok, next}
    end
  end

  @impl true
  def handle_info({:expire, id}, s) do
    case Map.get(s.holds, id) do
      %{status: :pending, qty: qty} = hold ->
        next = %{
          s
          | available: s.available + qty,
            reserved: s.reserved - qty,
            holds: Map.put(s.holds, id, %{hold | status: :expired})
        }

        {:noreply, next}

      _ ->
        {:noreply, s}
    end
  end
end
