defmodule GenServerFlowDemo do
  use GenServer

  def start_link, do: GenServer.start_link(__MODULE__, [])

  def whoami_client(caller), do: self() == caller
  def same_pid_inside_callback?(srv), do: GenServer.call(srv, :same_as_caller?)
  def push_async(srv, item), do: GenServer.cast(srv, {:push, item})
  def history(srv), do: GenServer.call(srv, :history)

  @impl true
  def init(initial), do: {:ok, initial}

  @impl true
  def handle_cast({:push, item}, list), do: {:noreply, list ++ [item]}

  @impl true
  def handle_call(:same_as_caller?, {caller_pid, _ref}, list) do
    {:reply, self() == caller_pid, list}
  end

  def handle_call(:history, _from, list), do: {:reply, list, list}

  def run do
    {:ok, srv} = start_link()
    push_async(srv, :a)
    push_async(srv, :b)

    IO.inspect(whoami_client(self()))
    IO.inspect(same_pid_inside_callback?(srv))
    IO.inspect(history(srv))
  end
end
