defmodule Dojo.Runner do
  @moduledoc """
  Arma y ejecuta las corridas según el tipo de ejercicio.

  - predict / complete / implement / find_bug: archivos del alumno + tests ocultos.
  - project: igual, pero solo con los tests de las etapas desbloqueadas.
  - write_tests: los tests del alumno se corren contra la implementación de
    referencia (deben pasar) y contra cada implementación con bug (deben fallar).
  """

  alias Dojo.Catalog.Exercise
  alias Dojo.Runner.{Pool, Result, Sandbox}

  @doc """
  Ejecuta el ejercicio con los archivos dados (%{ruta => contenido}).
  `opts[:stages_passed]` indica cuántas etapas de un project ya se superaron.
  """
  def run_exercise(%Exercise{type: "write_tests"} = ex, files, _opts) do
    student = Map.take(files, Exercise.editable_paths(ex))
    test_paths = student |> Map.keys() |> Enum.filter(&String.ends_with?(&1, ".exs")) |> Enum.sort()
    impl = Map.reject(ex.solution, fn {path, _} -> Map.has_key?(ex.starter, path) end)

    targets = [{:reference, "Implementación correcta", impl} | Enum.map(ex.bugs, &{&1.id, &1.title, Map.merge(impl, &1.files)})]

    results =
      targets
      |> Task.async_stream(
        fn {id, title, impl_files} ->
          job = build_job(ex, Map.merge(impl_files, student), compile_paths(impl_files), test_paths)
          {id, title, execute(job)}
        end,
        timeout: :infinity,
        max_concurrency: 2
      )
      |> Enum.map(fn {:ok, r} -> r end)

    [{:reference, _, ref} | bugs] = results

    bug_results =
      Enum.map(bugs, fn {id, title, r} ->
        detected = r.status in ["failed", "timeout"] and r.summary.failed > 0
        %{id: id, title: title, detected: detected, headline: r.headline, summary: r.summary}
      end)

    all_detected = Enum.all?(bug_results, & &1.detected)

    status =
      cond do
        ref.status == "compile_error" -> "compile_error"
        ref.status != "passed" -> "failed"
        not all_detected -> "failed"
        true -> "passed"
      end

    headline =
      cond do
        ref.status == "compile_error" -> ref.headline
        ref.status != "passed" -> "Tus tests fallan contra la implementación CORRECTA: algún test exige algo que no corresponde."
        not all_detected -> "Tus tests pasan con la implementación correcta, pero no detectan #{Enum.count(bug_results, &(!&1.detected))} de #{length(bug_results)} bugs."
        true -> "¡Excelente! Tus tests aceptan la implementación correcta y detectan todos los bugs."
      end

    %{ref | status: status, headline: headline}
    |> Map.put(:bug_results, bug_results)
  end

  def run_exercise(%Exercise{type: "project", stages: stages} = ex, files, opts) when stages != [] do
    passed_before = Keyword.get(opts, :stages_passed, 0)
    unlocked = min(passed_before + 1, length(stages))
    active = Enum.take(stages, unlocked)
    test_paths = active |> Enum.flat_map(& &1.tests) |> Enum.map(&"test/#{&1}")

    result = run_standard(ex, files, test_paths)

    stage_results =
      stages
      |> Enum.with_index()
      |> Enum.map(fn {stage, i} ->
        stage_files = MapSet.new(stage.tests, &"test/#{&1}")
        stage_tests = Enum.filter(result.tests, &MapSet.member?(stage_files, &1.file))

        passed =
          i < unlocked and result.status not in ["compile_error", "timeout", "memory", "crashed"] and
            stage_tests != [] and Enum.all?(stage_tests, &(&1.status == "passed"))

        %{id: stage.id, title: stage.title, unlocked: i < unlocked, passed: passed}
      end)

    # Etapas superadas consecutivas desde la primera.
    passed_now = stage_results |> Enum.take_while(& &1.passed) |> length()
    stages_passed = max(passed_before, passed_now)
    all_done = stages_passed == length(stages)

    status = if result.status == "passed" and not all_done, do: "stage_passed", else: result.status

    headline =
      cond do
        all_done and result.status == "passed" -> "¡Proyecto completo! Pasaste todas las etapas."
        status == "stage_passed" -> "¡Etapa superada! Se desbloqueó la etapa #{stages_passed + 1}: #{Enum.at(stages, stages_passed).title}."
        true -> result.headline
      end

    result
    |> Map.merge(%{status: status, headline: headline})
    |> Map.put(:stages, stage_results)
    |> Map.put(:stages_passed, stages_passed)
  end

  def run_exercise(%Exercise{} = ex, files, _opts) do
    run_standard(ex, files, ex.tests |> Map.keys() |> Enum.sort() |> Enum.map(&"test/#{&1}"))
  end

  defp run_standard(ex, files, test_paths) do
    student = Map.merge(ex.starter, Map.take(files, Exercise.editable_paths(ex)))
    tests = Map.new(ex.tests, fn {p, c} -> {"test/#{p}", c} end)
    job = build_job(ex, Map.merge(student, tests), compile_paths(student), test_paths)
    execute(job)
  end

  defp compile_paths(files), do: files |> Map.keys() |> Enum.filter(&String.ends_with?(&1, ".ex")) |> Enum.sort()

  defp build_job(ex, files, compile, tests) do
    %{
      files: files,
      compile: compile,
      tests: tests,
      timeout_ms: ex.timeout_ms || Dojo.Config.default_timeout_ms(),
      memory_mb: ex.memory_mb || Dojo.Config.default_memory_mb()
    }
  end

  defp execute(job) do
    case Pool.run(fn -> Sandbox.run(job) end) do
      {:ok, raw} -> Result.build(raw)
      {:error, reason} -> internal_error(reason)
    end
  end

  defp internal_error(reason) do
    %{
      status: "crashed",
      headline: "Error interno al ejecutar (la plataforma sigue funcionando): #{inspect(reason)}",
      summary: %{total: 0, passed: 0, failed: 0},
      tests: [],
      compile_errors: [],
      warnings: [],
      module_failures: [],
      output: "",
      raw_output: "",
      elapsed_ms: 0
    }
  end
end
