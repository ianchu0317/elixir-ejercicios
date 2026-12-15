defmodule PingServer do
  def start do
    spawn(fn -> loop(0) end)
  end

  defp loop(hits) do
    receive do
      {:ping, caller, seq} ->
        next = hits + 1
        send(caller, {:pong, seq, next})
        loop(next)

      {:stop, caller} ->
        send(caller, :stopped)
    end
  end
end
