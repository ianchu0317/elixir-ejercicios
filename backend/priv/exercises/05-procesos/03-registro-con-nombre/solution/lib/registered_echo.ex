defmodule RegisteredEcho do
  def start(name \\ :echo_server) when is_atom(name) do
    case Process.whereis(name) do
      nil ->
        pid = spawn(fn -> loop() end)
        Process.register(pid, name)
        {:ok, pid}

      _pid ->
        {:error, :already_started}
    end
  end

  def echo(name \\ :echo_server, msg) when is_atom(name) do
    case Process.whereis(name) do
      nil ->
        {:error, :not_running}

      _pid ->
        send(name, {:echo, msg, self()})

        receive do
          {:reply, reply} -> {:ok, reply}
        after
          500 -> {:error, :timeout}
        end
    end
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
