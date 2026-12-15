defmodule SafeClient do
  def call(server_pid, payload, timeout_ms \\ 500) do
    mref = Process.monitor(server_pid)
    ref = make_ref()
    send(server_pid, {payload, self(), ref})

    receive do
      {^ref, reply} ->
        Process.demonitor(mref, [:flush])
        {:ok, reply}

      {:DOWN, ^mref, :process, ^server_pid, _reason} ->
        {:error, :server_down}
    after
      timeout_ms ->
        Process.demonitor(mref, [:flush])
        {:error, :timeout}
    end
  end
end
