defmodule QuotaServer do
  @moduledoc "Solución de referencia."

  def start(initial) when is_integer(initial) and initial >= 0 do
    spawn(fn -> loop(initial) end)
  end

  def claim(server, amount \\ 1) when is_integer(amount) and amount > 0 do
    call(server, {:claim, amount})
  end

  def release(server, amount \\ 1) when is_integer(amount) and amount > 0 do
    call(server, {:release, amount})
  end

  def available(server) do
    call(server, :available)
  end

  defp call(server, request) do
    ref = make_ref()
    send(server, {:request, self(), ref, request})

    receive do
      {^ref, reply} -> reply
    after
      2_000 -> exit(:timeout)
    end
  end

  defp loop(avail) do
    receive do
      {:request, caller, ref, {:claim, amount}} when amount <= avail ->
        next = avail - amount
        send(caller, {ref, {:ok, next}})
        loop(next)

      {:request, caller, ref, {:claim, _amount}} ->
        send(caller, {ref, {:error, :sold_out}})
        loop(avail)

      {:request, caller, ref, {:release, amount}} ->
        send(caller, {ref, :ok})
        loop(avail + amount)

      {:request, caller, ref, :available} ->
        send(caller, {ref, avail})
        loop(avail)

      _unexpected ->
        loop(avail)
    end
  end
end
