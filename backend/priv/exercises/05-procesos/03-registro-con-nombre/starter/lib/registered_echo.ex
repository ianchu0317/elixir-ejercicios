defmodule RegisteredEcho do
  def start(name \\ :echo_server) when is_atom(name) do
    _ = name
    :todo
  end

  def echo(name \\ :echo_server, msg) when is_atom(name) do
    _ = {name, msg}
    :todo
  end

  def stop(name \\ :echo_server) do
    if pid = Process.whereis(name) do
      ref = Process.monitor(pid)
      send(pid, :stop)

      receive do
        {:DOWN, ^ref, :process, ^pid, _} -> :ok
      after
        500 -> :timeout
      end
    else
      :ok
    end
  end

  defp loop do
    receive do
      {:echo, msg, caller} ->
        send(caller, {:reply, msg})
        loop()

      :stop ->
        :ok
    end
  end
end
