defmodule DojoRunner.Main do
  @moduledoc """
  Punto de entrada dentro de la VM aislada.

  Recibe la ruta de un `job.json`, compila el código del alumno, carga los tests
  y corre ExUnit con `DojoRunner.Formatter`. Todo resultado se escribe como
  eventos JSON (una línea por evento) en `events.jsonl`, para no mezclarlo con
  lo que el alumno imprime por stdout.
  """

  alias DojoRunner.{Events, IOCollector}

  def run([job_path | _]) do
    job = job_path |> File.read!() |> Jason.decode!()
    dir = Path.dirname(Path.expand(job_path))
    File.cd!(dir)

    {:ok, _} = Events.start_link(Path.join(dir, Map.get(job, "events_file", "events.jsonl")))

    if words = job["max_heap_words"] do
      :erlang.system_flag(:max_heap_size, %{size: words, kill: true, error_logger: true})
    end

    Events.emit(%{event: "started"})

    collector = IOCollector.start()
    code_gl = Process.group_leader()
    Process.group_leader(self(), collector)

    result =
      case compile(Map.get(job, "compile", []), "code") do
        :ok -> run_tests(job, collector)
        :error -> :compile_error
      end

    Process.group_leader(self(), code_gl)
    Events.emit(%{event: "done", result: to_string(result), general_output: IOCollector.take(collector, :general)})
    Events.close()
    System.halt(if(result == :compile_error, do: 3, else: 0))
  end

  def run(_), do: System.halt(2)

  defp compile([], _phase), do: :ok

  defp compile(files, phase) do
    files = Enum.map(files, &Path.expand/1)

    {status, errors, warnings} =
      try do
        case Kernel.ParallelCompiler.compile(files, return_diagnostics: true) do
          {:ok, _mods, %{compile_warnings: w, runtime_warnings: r}} -> {:ok, [], w ++ r}
          {:error, errors, %{compile_warnings: w, runtime_warnings: r}} -> {:error, errors, w ++ r}
        end
      rescue
        e -> {:error, [%{file: nil, position: 0, message: Exception.message(e), severity: :error}], []}
      end

    if warnings != [] do
      Events.emit(%{event: "warnings", phase: phase, diagnostics: Enum.map(warnings, &diag/1)})
    end

    case status do
      :ok ->
        :ok

      :error ->
        Events.emit(%{event: "compile_error", phase: phase, diagnostics: Enum.map(errors, &diag/1)})
        :error
    end
  end

  defp require_tests(files) do
    files = Enum.map(files, &Path.expand/1)

    try do
      case Kernel.ParallelCompiler.require(files, return_diagnostics: true) do
        {:ok, _mods, _} ->
          :ok

        {:error, errors, _} ->
          Events.emit(%{event: "compile_error", phase: "tests", diagnostics: Enum.map(errors, &diag/1)})
          :error
      end
    rescue
      e ->
        Events.emit(%{
          event: "compile_error",
          phase: "tests",
          diagnostics: [%{file: nil, line: nil, message: Exception.message(e), severity: "error"}]
        })

        :error
    end
  end

  defp run_tests(job, collector) do
    timeout = Map.get(job, "test_timeout_ms", 10_000)

    ExUnit.start(
      autorun: false,
      formatters: [DojoRunner.Formatter],
      max_cases: 1,
      timeout: timeout,
      seed: 0,
      capture_log: true,
      exclude: []
    )

    Application.put_env(:dojo_runner, :collector, collector)

    case require_tests(Map.get(job, "tests", [])) do
      :ok ->
        ExUnit.run()
        :ok

      :error ->
        :compile_error
    end
  end

  defp diag(d) do
    {line, col} =
      case Map.get(d, :position) do
        {l, c} -> {l, c}
        l when is_integer(l) -> {l, nil}
        _ -> {nil, nil}
      end

    %{
      file: d |> Map.get(:file) |> rel(),
      line: line,
      column: col,
      message: d |> Map.get(:message, "") |> to_string(),
      severity: d |> Map.get(:severity, :error) |> to_string()
    }
  end

  defp rel(nil), do: nil
  defp rel(file), do: Path.relative_to(to_string(file), File.cwd!())
end
