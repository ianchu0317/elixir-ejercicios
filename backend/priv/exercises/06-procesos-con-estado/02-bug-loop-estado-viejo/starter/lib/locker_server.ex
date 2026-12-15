defmodule LockerServer do
  def start(locker_ids) do
    initial = MapSet.new(locker_ids)
    spawn(fn -> loop(initial) end)
  end

  def take(server, id), do: call(server, {:take, id})
  def release(server, id), do: call(server, {:release, id})
  def free_count(server), do: call(server, :count)

  defp call(server, op) do
    ref = make_ref()
    send(server, {op, self(), ref})

    receive do
      {^ref, reply} -> reply
    after
      1_000 -> exit(:timeout)
    end
  end

  defp loop(free) do
    receive do
      {{:take, id}, caller, ref} ->
        if MapSet.member?(free, id) do
          _next = MapSet.delete(free, id)
          send(caller, {ref, :ok})
          loop(free)
        else
          send(caller, {ref, {:error, :already_taken}})
          loop(free)
        end

      {{:release, id}, caller, ref} ->
        _next = MapSet.put(free, id)
        send(caller, {ref, :ok})
        loop(free)

      {:count, caller, ref} ->
        send(caller, {ref, MapSet.size(free)})
        loop(free)
    end
  end
end
