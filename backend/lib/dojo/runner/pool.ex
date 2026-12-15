defmodule Dojo.Runner.Pool do
  @moduledoc """
  Cola de ejecuciones con un máximo de trabajos simultáneos.

  Cada trabajo corre en una Task supervisada (fuera del Pool), así un
  problema en una ejecución nunca bloquea ni tumba la cola.
  """
  use GenServer

  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "Ejecuta `fun` cuando haya lugar y devuelve su resultado (bloquea al llamador)."
  def run(fun, timeout \\ :infinity) do
    GenServer.call(__MODULE__, {:run, fun}, timeout)
  end

  @impl true
  def init(opts) do
    max = Keyword.get(opts, :max, Dojo.Config.max_concurrent_runs())
    {:ok, %{max: max, running: %{}, queue: :queue.new()}}
  end

  @impl true
  def handle_call({:run, fun}, from, state) do
    state = %{state | queue: :queue.in({fun, from}, state.queue)}
    {:noreply, dispatch(state)}
  end

  @impl true
  def handle_info({ref, result}, state) when is_reference(ref) do
    Process.demonitor(ref, [:flush])
    {from, running} = Map.pop(state.running, ref)
    if from, do: GenServer.reply(from, {:ok, result})
    {:noreply, dispatch(%{state | running: running})}
  end

  def handle_info({:DOWN, ref, :process, _pid, reason}, state) do
    {from, running} = Map.pop(state.running, ref)
    if from, do: GenServer.reply(from, {:error, reason})
    {:noreply, dispatch(%{state | running: running})}
  end

  defp dispatch(state) do
    if map_size(state.running) < state.max do
      case :queue.out(state.queue) do
        {{:value, {fun, from}}, queue} ->
          task = Task.Supervisor.async_nolink(Dojo.RunnerTasks, fun)
          dispatch(%{state | queue: queue, running: Map.put(state.running, task.ref, from)})

        {:empty, _} ->
          state
      end
    else
      state
    end
  end
end
