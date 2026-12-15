defmodule MiniKeeper do
  def start(worker_fun) when is_function(worker_fun, 0) do
    spawn(fn ->
      worker = spawn_link(worker_fun)
      loop(worker_fun, worker, 0)
    end)
  end

  def status(keeper) do
    ref = make_ref()
    send(keeper, {:status, self(), ref})

    receive do
      {^ref, info} -> info
    after
      1_000 -> exit(:timeout)
    end
  end

  defp loop(worker_fun, worker, restarts) do
    receive do
      {:status, caller, ref} ->
        send(caller, {ref, %{worker: worker, restarts: restarts}})
        loop(worker_fun, worker, restarts)

      {:DOWN, _ref, :process, ^worker, :normal} ->
        loop(worker_fun, nil, restarts)

      {:DOWN, _ref, :process, ^worker, _reason} ->
        next = spawn_link(worker_fun)
        loop(worker_fun, next, restarts + 1)
    end
  end
end
