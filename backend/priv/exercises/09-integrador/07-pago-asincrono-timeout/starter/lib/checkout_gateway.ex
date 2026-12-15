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
  def handle_call(_msg, _from, state), do: {:reply, :todo, state}
end
