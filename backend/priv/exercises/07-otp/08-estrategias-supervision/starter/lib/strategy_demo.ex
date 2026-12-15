defmodule StrategyDemo do
  defmodule Box do
    def child_spec(id) do
      %{id: id, start: {Agent, :start_link, [fn -> 0 end]}}
    end
  end

  defp scenario(strategy) do
    children = [Box.child_spec(:first), Box.child_spec(:second), Box.child_spec(:third)]
    {:ok, sup} = Supervisor.start_link(children, strategy: strategy)

    pids = Map.new(Supervisor.which_children(sup), fn {id, pid, _, _} -> {id, pid} end)
    Enum.each(pids, fn {_id, pid} -> Agent.update(pid, fn _ -> 99 end) end)

    ref = Process.monitor(pids[:second])
    Process.exit(pids[:second], :kill)
    receive do {:DOWN, ^ref, :process, _, _} -> :ok end
    Process.sleep(30)

    after_pids = Map.new(Supervisor.which_children(sup), fn {id, pid, _, _} -> {id, pid} end)
    snapshot = {Agent.get(after_pids[:first], & &1), Agent.get(after_pids[:second], & &1), Agent.get(after_pids[:third], & &1)}
    Supervisor.stop(sup)
    snapshot
  end

  def run do
    IO.inspect(scenario(:rest_for_one))
    IO.inspect(scenario(:one_for_all))
  end
end
