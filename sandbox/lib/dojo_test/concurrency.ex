defmodule DojoTest.Concurrency do
  @moduledoc """
  Helpers para tests de concurrencia deterministas.

  - `race/3`: lanza `n` procesos que esperan una señal `:go` y arrancan todos a
    la vez (barrera), así se maximiza la contención sin depender de sleeps.
  - `repeat/2`: repite un escenario varias veces para detectar race conditions
    que no aparecen en una sola corrida.
  """

  @doc "Ejecuta `fun.(i)` en `n` procesos que compiten al mismo tiempo. Devuelve los resultados en orden."
  def race(n, fun, timeout \\ 5_000) when n > 0 do
    parent = self()

    tasks =
      for i <- 1..n do
        Task.async(fn ->
          send(parent, {:ready, self()})

          receive do
            :go -> fun.(i)
          after
            timeout -> exit(:barrier_timeout)
          end
        end)
      end

    for _ <- tasks do
      receive do
        {:ready, _} -> :ok
      after
        timeout -> raise "no todos los procesos llegaron a la barrera"
      end
    end

    Enum.each(tasks, &send(&1.pid, :go))
    Task.await_many(tasks, timeout)
  end

  @doc "Corre `fun.(round)` `times` veces. Útil para escenarios con condiciones de carrera."
  def repeat(times, fun) do
    for round <- 1..times, do: fun.(round)
  end

  @doc "Ejecuta `fun` concurrentemente sobre `enum` con timeout explícito."
  def concurrently(enum, fun, opts \\ []) do
    enum
    |> Task.async_stream(fun,
      max_concurrency: Keyword.get(opts, :max_concurrency, 100),
      timeout: Keyword.get(opts, :timeout, 5_000),
      ordered: true
    )
    |> Enum.map(fn {:ok, v} -> v end)
  end
end

defmodule DojoTest.Net do
  @moduledoc "Helpers de red para tests (puerto libre)."

  def free_port do
    {:ok, socket} = :gen_tcp.listen(0, [:binary, active: false, reuseaddr: true])
    {:ok, port} = :inet.port(socket)
    :gen_tcp.close(socket)
    port
  end
end
