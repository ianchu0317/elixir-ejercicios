defmodule RpcClient do
  def start_server(table, delays_ms \\ %{}) do
    spawn(fn -> server_loop(table, delays_ms) end)
  end

  def query(server, key, timeout_ms \\ 500) do
    send(server, {:get, key, self()})

    receive do
      {:reply, value} -> {:ok, value}
    after
      timeout_ms -> {:error, :timeout}
    end
  end

  defp server_loop(table, delays_ms) do
    receive do
      {:get, key, caller} ->
        if delay = Map.get(delays_ms, key), do: Process.sleep(delay)
        send(caller, {:reply, Map.get(table, key)})
        server_loop(table, delays_ms)
    end
  end
end
