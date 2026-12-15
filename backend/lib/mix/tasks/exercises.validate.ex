defmodule Mix.Tasks.Exercises.Validate do
  @shortdoc "Valida los ejercicios: starter falla, solución pasa, bugs detectados"
  @moduledoc """
  Puerta de calidad de los ejercicios. Para cada ejercicio verifica:

    * formato (frontmatter, 2 o 3 pistas, carpetas starter/tests/solution);
    * que el **starter falle** los tests (y que compile, salvo `starter_compiles: false`);
    * que la **solución de referencia pase** (en project: todas las etapas);
    * en `write_tests`: que los tests de referencia pasen contra la implementación
      correcta y detecten **cada** implementación con bug.

  Usa exactamente el mismo runner aislado que la aplicación.

      mix exercises.validate                        # todos los módulos
      mix exercises.validate --only 01-fundamentos  # solo un módulo (en paralelo)
      mix exercises.validate 05-procesos            # filtro libre por subcadena en el id
  """
  use Mix.Task

  alias Dojo.Catalog
  alias Dojo.Catalog.{Exercise, Parser}

  @impl true
  def run(args) do
    Mix.Task.run("app.config")
    {:ok, _} = Application.ensure_all_started([:jason, :yaml_elixir, :crypto])

    {opts, rest, _invalid} = OptionParser.parse(args, strict: [only: :string])
    only = opts[:only]
    filter = List.first(rest)
    concurrency = System.schedulers_online() |> min(8) |> max(2)

    {:ok, _} = Task.Supervisor.start_link(name: Dojo.RunnerTasks)
    {:ok, _} = Dojo.Runner.Pool.start_link(max: concurrency)

    all_modules = Catalog.load!()

    modules =
      if only do
        matched = Enum.filter(all_modules, &matches_only?(&1.id, only))

        if matched == [] do
          Mix.raise("No se encontró ningún módulo para --only #{only}")
        end

        matched
      else
        all_modules
      end

    exercises =
      modules
      |> Enum.flat_map(& &1.exercises)
      |> Enum.filter(&(filter == nil or String.contains?(&1.id, filter)))

    module_problems = Enum.flat_map(modules, &module_problems/1)

    Mix.shell().info("Validando #{length(exercises)} ejercicios (concurrencia #{concurrency})…\n")
    started = System.monotonic_time(:millisecond)

    results =
      exercises
      |> Task.async_stream(&validate/1, timeout: :infinity, max_concurrency: concurrency, ordered: true)
      |> Enum.map(fn {:ok, r} -> r end)

    Enum.each(results, &print/1)

    for p <- module_problems, do: Mix.shell().error("✘ #{p}")

    failed = Enum.count(results, &(&1.errors != []))
    secs = Float.round((System.monotonic_time(:millisecond) - started) / 1000, 1)

    Mix.shell().info("\n#{length(results) - failed}/#{length(results)} ejercicios OK (#{secs} s)")

    if failed > 0 or module_problems != [] do
      Mix.raise("La validación falló")
    end
  end

  defp matches_only?(module_id, only) do
    module_id == only or String.starts_with?(module_id, only <> "-")
  end

  defp module_problems(m) do
    []
    |> add_if(m.readings == [] and not String.starts_with?(m.id, "00"), "#{m.id}: module.md no tiene `readings`")
    |> add_if(m.theory == "", "#{m.id}: module.md no tiene teoría")
  end

  @doc false
  def validate(%Exercise{} = ex) do
    errors = ex.problems ++ structure_errors(ex)

    errors =
      if errors == [] do
        errors ++ check_starter(ex) ++ check_solution(ex)
      else
        errors
      end

    %{id: ex.id, type: ex.type, errors: errors}
  end

  defp structure_errors(ex) do
    []
    |> add_if(ex.starter == %{}, "falta starter/")
    |> add_if(ex.solution == %{}, "falta solution/")
    |> add_if(ex.type != "write_tests" and ex.tests == %{}, "falta tests/")
    |> add_if(ex.type == "write_tests" and ex.bugs == [], "write_tests sin bugs/")
    |> add_if(ex.type == "project" and ex.stages == [], "project sin stages en el frontmatter")
    |> add_if(
      ex.type == "project" and
        Enum.any?(ex.stages, fn s -> Enum.any?(s.tests, &(not Map.has_key?(ex.tests, &1))) end),
      "una etapa referencia un archivo de test que no existe"
    )
    |> add_if(
      Enum.any?(Map.keys(ex.solution), &(not Map.has_key?(ex.starter, &1))) and ex.type not in ["write_tests"],
      "solution/ tiene archivos que no están en starter/ (el alumno no podría crearlos)"
    )
  end

  defp check_starter(ex) do
    result = Dojo.Runner.run_exercise(ex, ex.starter, stages_passed: 0)
    starter_compiles = starter_compiles?(ex)

    []
    |> add_if(result.status == "passed", "el STARTER pasa los tests (debería fallar)")
    |> add_if(
      starter_compiles and result.status == "compile_error",
      "el starter no compila: " <> first_compile_error(result)
    )
    |> add_if(result.status in ["timeout", "memory", "crashed"], "el starter terminó con #{result.status}")
  end

  defp check_solution(ex) do
    files = Map.merge(ex.starter, Map.take(ex.solution, Map.keys(ex.starter)))
    stages_passed = max(length(ex.stages) - 1, 0)
    result = Dojo.Runner.run_exercise(ex, files, stages_passed: stages_passed)

    if result.status == "passed" do
      []
    else
      detail =
        cond do
          result.compile_errors != [] -> first_compile_error(result)
          Map.has_key?(result, :bug_results) -> bug_detail(result)
          true -> failing_detail(result)
        end

      ["la SOLUCIÓN no pasa (#{result.status}): #{result.headline} #{detail}"]
    end
  end

  defp starter_compiles?(ex) do
    meta = ex.dir |> Path.join("exercise.md") |> File.read!() |> Parser.split_frontmatter() |> elem(0)
    meta["starter_compiles"] != false
  end

  defp first_compile_error(result) do
    case result.compile_errors do
      [e | _] -> "#{e["where"]} #{e["message"]}"
      [] -> ""
    end
  end

  defp failing_detail(result) do
    result.tests
    |> Enum.reject(&(&1.status == "passed"))
    |> Enum.take(3)
    |> Enum.map_join("; ", fn t ->
      msg = t.failures |> List.first(%{}) |> Map.get("message", "") |> String.slice(0, 200)
      "[#{t.name}] #{msg}"
    end)
  end

  defp bug_detail(result) do
    result.bug_results |> Enum.reject(& &1.detected) |> Enum.map_join(", ", &"bug no detectado: #{&1.id}")
  end

  defp print(%{id: id, type: type, errors: []}), do: Mix.shell().info("✔ #{id} (#{type})")

  defp print(%{id: id, type: type, errors: errors}) do
    Mix.shell().error("✘ #{id} (#{type})")
    for e <- errors, do: Mix.shell().error("    - #{e}")
  end

  defp add_if(list, true, msg), do: list ++ [msg]
  defp add_if(list, false, _), do: list
end
