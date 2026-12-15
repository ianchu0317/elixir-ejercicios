defmodule ReportServer do
  use GenServer

  def start_link, do: GenServer.start_link(__MODULE__, 0)
  def ping(srv), do: GenServer.call(srv, :ping)
  def generated_count(srv), do: GenServer.call(srv, :count)
  def generate(srv, slow_fun), do: GenServer.call(srv, {:generate, slow_fun}, 3_000)

  @impl true
  def init(count), do: {:ok, count}

  @impl true
  def handle_call(:ping, _from, count), do: {:reply, :pong, count}
  def handle_call(:count, _from, count), do: {:reply, count, count}

  def handle_call({:generate, slow_fun}, from, count) do
    server = self()

    Task.start(fn ->
      result = slow_fun.()
      send(server, {:report_ready, from, result})
    end)

    {:noreply, count}
  end

  @impl true
  def handle_info({:report_ready, from, result}, count) do
    GenServer.reply(from, {:ok, result})
    {:noreply, count + 1}
  end
end
