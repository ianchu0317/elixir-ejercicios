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
    sales =
      case File.read(path) do
        {:ok, bin} -> :erlang.binary_to_term(bin)
        {:error, :enoent} -> default
      end

    {:ok, %{path: path, sales: sales}}
  end

  @impl true
  def handle_call(:all_sales, _from, s), do: {:reply, s.sales, s}

  def handle_call({:record_sale, order_id, amount}, _from, s) do
    next_sales = Map.put(s.sales, order_id, amount)
    persist!(s.path, next_sales)
    {:reply, :ok, %{s | sales: next_sales}}
  end

  defp persist!(path, map) do
    tmp = path <> ".tmp"
    File.mkdir_p!(Path.dirname(path))
    File.write!(tmp, :erlang.term_to_binary(map))
    File.rename!(tmp, path)
  end
end
