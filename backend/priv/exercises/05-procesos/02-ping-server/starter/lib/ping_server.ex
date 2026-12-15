defmodule PingServer do
  def start do
    spawn(fn -> loop(0) end)
  end

  defp loop(hits) do
    receive do
      {:ping, _caller, _seq} ->
        _ = hits
        :todo

      {:stop, _caller} ->
        :todo
    end
  end
end
