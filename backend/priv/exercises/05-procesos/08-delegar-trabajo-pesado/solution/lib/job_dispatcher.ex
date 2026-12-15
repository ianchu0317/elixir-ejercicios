defmodule JobDispatcher do
  def start do
    spawn(fn -> loop(%{jobs: %{}, completed: 0, failed: 0}) end)
  end

  def submit_async(server, job_id, fun) when is_function(fun, 0) do
    send(server, {:submit, job_id, fun, self()})
    :accepted
  end

  def stats(server) do
    ref = make_ref()
    send(server, {:stats, self(), ref})

    receive do
      {^ref, reply} -> reply
    after
      1_000 -> exit(:timeout)
    end
  end

  defp loop(state) do
    receive do
      {:submit, job_id, fun, caller} ->
        {_pid, mref} =
          spawn_monitor(fn ->
            res = fun.()
            exit({:job_done_ok, res})
          end)

        jobs = Map.put(state.jobs, mref, %{job_id: job_id, caller: caller})
        loop(%{state | jobs: jobs})

      {:stats, caller, ref} ->
        reply = %{
          in_flight: map_size(state.jobs),
          completed: state.completed,
          failed: state.failed
        }

        send(caller, {ref, reply})
        loop(state)

      {:DOWN, mref, :process, _pid, {:job_done_ok, result}} ->
        case Map.pop(state.jobs, mref) do
          {nil, _} ->
            loop(state)

          {%{job_id: job_id, caller: caller}, jobs} ->
            send(caller, {:job_ok, job_id, result})
            loop(%{state | jobs: jobs, completed: state.completed + 1})
        end

      {:DOWN, mref, :process, _pid, reason} ->
        case Map.pop(state.jobs, mref) do
          {nil, _} ->
            loop(state)

          {%{job_id: job_id, caller: caller}, jobs} ->
            send(caller, {:job_error, job_id, reason})
            loop(%{state | jobs: jobs, failed: state.failed + 1})
        end
    end
  end
end
