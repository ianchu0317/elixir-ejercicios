defmodule DurableLedger do
  use GenServer

  def start_link(opts) do
    name = Keyword.fetch!(opts, :name)
    path = Keyword.fetch!(opts, :path)
    default = Keyword.get(opts, :default, %{})
    GenServer.start_link(__MODULE__, {path, default}, name: name)
  end

  def record_sale(server, order_id, amount) do
    GenServer.call(server, {:record_sale, order_id, amount})
  end

  def all_sales(server) do
    GenServer.call(server, :all_sales)
  end

  @impl true
  def init({path, default}) do
    {:ok, %{path: path, sales: default}}
  end

  @impl true
  def handle_call(_msg, _from, state) do
    {:reply, :todo, state}
  end
end
