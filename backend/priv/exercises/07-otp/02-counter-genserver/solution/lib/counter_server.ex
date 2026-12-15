defmodule CounterServer do
  use GenServer

  def start_link(initial \\ 0) when is_integer(initial) and initial >= 0 do
    GenServer.start_link(__MODULE__, initial)
  end

  def value(srv), do: GenServer.call(srv, :value)
  def increment(srv, amount \\ 1) when amount > 0, do: GenServer.call(srv, {:increment, amount})
  def decrement(srv, amount \\ 1) when amount > 0, do: GenServer.call(srv, {:decrement, amount})
  def reset(srv), do: GenServer.cast(srv, :reset)

  @impl true
  def init(initial), do: {:ok, initial}

  @impl true
  def handle_call(:value, _from, count), do: {:reply, count, count}

  def handle_call({:increment, n}, _from, count) do
    next = count + n
    {:reply, next, next}
  end

  def handle_call({:decrement, n}, _from, count) when count >= n do
    next = count - n
    {:reply, {:ok, next}, next}
  end

  def handle_call({:decrement, _n}, _from, count) do
    {:reply, {:error, :underflow}, count}
  end

  @impl true
  def handle_cast(:reset, _count), do: {:noreply, 0}
end
