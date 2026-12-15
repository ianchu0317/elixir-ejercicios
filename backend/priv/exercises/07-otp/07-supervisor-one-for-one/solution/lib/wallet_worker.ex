defmodule WalletWorker do
  use GenServer

  def start_link(opts) do
    name = Keyword.fetch!(opts, :name)
    initial = Keyword.get(opts, :initial, 100)
    GenServer.start_link(__MODULE__, initial, name: name)
  end

  def balance(name), do: GenServer.call(name, :balance)
  def deposit(name, amount), do: GenServer.call(name, {:deposit, amount})
  def crash(name), do: GenServer.cast(name, :boom)

  @impl true
  def init(initial), do: {:ok, initial}

  @impl true
  def handle_call(:balance, _from, bal), do: {:reply, bal, bal}
  def handle_call({:deposit, n}, _from, bal), do: {:reply, bal + n, bal + n}

  @impl true
  def handle_cast(:boom, _bal), do: raise("crash simulado")
end
