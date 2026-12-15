defmodule IdempotentOrders do
  use GenServer

  def start_link(stock), do: GenServer.start_link(__MODULE__, stock)
  def reserve(srv, user, qty), do: GenServer.call(srv, {:reserve, user, qty})
  def confirm(srv, res_id), do: GenServer.call(srv, {:confirm, res_id})
  def stats(srv), do: GenServer.call(srv, :stats)

  @impl true
  def init(stock) do
    {:ok, %{available: stock, reserved: 0, sold: 0, seq: 1, reservations: %{}}}
  end

  @impl true
  def handle_call(:stats, _from, s) do
    {:reply, %{available: s.available, reserved: s.reserved, sold: s.sold}, s}
  end

  def handle_call({:reserve, _user, qty}, _from, %{available: avail} = s) when avail < qty do
    {:reply, {:error, :insufficient}, s}
  end

  def handle_call({:reserve, user, qty}, _from, s) do
    id = "res-#{s.seq}"
    res = %{user: user, qty: qty, status: :pending, receipt: nil}

    next = %{
      s
      | available: s.available - qty,
        reserved: s.reserved + qty,
        seq: s.seq + 1,
        reservations: Map.put(s.reservations, id, res)
    }

    {:reply, {:ok, id}, next}
  end

  def handle_call({:confirm, id}, _from, s) do
    case Map.get(s.reservations, id) do
      nil ->
        {:reply, {:error, :not_found}, s}

      %{status: :confirmed, receipt: receipt} ->
        {:reply, {:ok, receipt}, s}

      %{status: :pending, qty: qty} = res ->
        receipt = %{ticket_code: "T-#{id}", qty: qty}
        updated_res = %{res | status: :confirmed, receipt: receipt}

        next = %{
          s
          | reserved: s.reserved - qty,
            sold: s.sold + qty,
            reservations: Map.put(s.reservations, id, updated_res)
        }

        {:reply, {:ok, receipt}, next}
    end
  end
end
