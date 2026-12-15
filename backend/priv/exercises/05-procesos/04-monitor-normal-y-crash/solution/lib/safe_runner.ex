defmodule SafeRunner do
  def run_isolated(fun, timeout_ms \\ 1_000) when is_function(fun, 0) do
    parent = self()
    req_ref = make_ref()

    {pid, mref} =
      spawn_monitor(fn ->
        send(parent, {:result, req_ref, fun.()})
      end)

    receive do
      {:result, ^req_ref, value} ->
        Process.demonitor(mref, [:flush])
        {:ok, value}

      {:DOWN, ^mref, :process, ^pid, reason} ->
        {:crashed, reason}
    after
      timeout_ms ->
        Process.exit(pid, :kill)
        Process.demonitor(mref, [:flush])
        {:error, :timeout}
    end
  end
end
