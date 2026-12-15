defmodule CheckoutGateway do
  use GenServer

  def start_link(stock), do: GenServer.start_link(__MODULE__, stock)
  def available(srv), do: GenServer.call(srv, :available)
  def sold(srv), do: GenServer.call(srv, :sold)

  def pay_and_buy(srv, qty, payment_fun, timeout_ms \\ 500) do
    GenServer.call(srv, {:pay_and_buy, qty, payment_fun, timeout_ms}, timeout_ms + 1_000)
  end

  @impl true
  def init(stock), do: {:ok, %{available: stock, sold: 0}}

  @impl true
  def handle_call(:available, _from, s), do: {:reply, s.available, s}
  def handle_call(:sold, _from, s), do: {:reply, s.sold, s}

  def handle_call({:pay_and_buy, qty, _fun, _t}, _from, %{available: avail} = s) when avail < qty do
    {:reply, {:error, :insufficient}, s}
  end

  def handle_call({:pay_and_buy, qty, payment_fun, timeout_ms}, from, s) do
    server = self()

    Task.start(fn ->
      outcome = run_payment(payment_fun, timeout_ms)
      send(server, {:payment_done, from, qty, outcome})
    end)

    {:noreply, %{s | available: s.available - qty}}
  end

  @impl true
  def handle_info({:payment_done, from, qty, {:ok, tx_id}}, s) do
    GenServer.reply(from, {:ok, tx_id})
    {:noreply, %{s | sold: s.sold + qty}}
  end

  def handle_info({:payment_done, from, qty, :timeout}, s) do
    GenServer.reply(from, {:error, :payment_timeout})
    {:noreply, %{s | available: s.available + qty}}
  end

  def handle_info({:payment_done, from, qty, :rejected}, s) do
    GenServer.reply(from, {:error, :payment_rejected})
    {:noreply, %{s | available: s.available + qty}}
  end

  defp run_payment(fun, timeout_ms) do
    parent = self()
    ref = make_ref()

    {pid, mref} =
      spawn_monitor(fn ->
        send(parent, {ref, fun.()})
      end)

    receive do
      {^ref, {:ok, tx_id}} ->
        Process.demonitor(mref, [:flush])
        {:ok, tx_id}

      {^ref, _other} ->
        Process.demonitor(mref, [:flush])
        :rejected

      {:DOWN, ^mref, :process, ^pid, _reason} ->
        :rejected
    after
      timeout_ms ->
        Process.exit(pid, :kill)
        Process.demonitor(mref, [:flush])
        :timeout
    end
  end
end
