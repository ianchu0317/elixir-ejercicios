defmodule CrowdSimulator do
  def simulate(0, _action_fun), do: %{ok: 0, errors: 0}

  def simulate(n_clients, action_fun) when n_clients > 0 and is_function(action_fun, 1) do
    parent = self()
    tag = make_ref()

    for i <- 1..n_clients do
      spawn(fn ->
        send(parent, {:client_done, tag, action_fun.(i)})
      end)
    end

    collect(n_clients, tag, %{ok: 0, errors: 0})
  end

  defp collect(0, _tag, acc), do: acc

  defp collect(remaining, tag, acc) do
    receive do
      {:client_done, ^tag, :ok} ->
        collect(remaining - 1, tag, %{acc | ok: acc.ok + 1})

      {:client_done, ^tag, {:error, _}} ->
        collect(remaining - 1, tag, %{acc | errors: acc.errors + 1})
    after
      3_000 -> exit(:timeout)
    end
  end
end
