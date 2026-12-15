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
  def init(initial) do
    _ = initial
    {:ok, :todo}
  end

  @impl true
  def handle_call(_msg, _from, state), do: {:reply, :todo, state}

  @impl true
  def handle_cast(_msg, state), do: {:noreply, state}
end
