defmodule Dojo.Runner.Result do
  @moduledoc """
  Convierte el resultado crudo de una ejecución (eventos JSON + salida) en el
  formato que consume la UI, con mensajes explicados en castellano.
  """

  alias Dojo.Runner.Explain

  def build(raw, opts \\ []) do
    events = raw.events
    by_type = Enum.group_by(events, & &1["event"])

    finished = Map.get(by_type, "test_finished", [])
    finished_ids = MapSet.new(finished, & &1["id"])

    unfinished =
      by_type
      |> Map.get("test_started", [])
      |> Enum.reject(&MapSet.member?(finished_ids, &1["id"]))

    compile_errors =
      by_type
      |> Map.get("compile_error", [])
      |> Enum.flat_map(fn ev -> Enum.map(ev["diagnostics"], &Map.put(&1, "phase", ev["phase"])) end)
      |> clean_diagnostics()
      |> Enum.map(&Explain.diagnostic/1)

    warnings =
      by_type
      |> Map.get("warnings", [])
      |> Enum.flat_map(& &1["diagnostics"])
      |> Enum.map(&Explain.diagnostic/1)

    module_failures =
      by_type
      |> Map.get("module_failed", [])
      |> Enum.flat_map(fn ev -> Enum.map(ev["failures"], &Explain.failure/1) end)

    tests =
      Enum.map(finished, &test_entry/1) ++
        Enum.map(unfinished, fn ev ->
          status = if raw.timed_out, do: "timeout", else: "crashed"

          %{
            id: ev["id"],
            name: ev["name"],
            describe: ev["describe"],
            file: ev["file"],
            status: status,
            duration_ms: nil,
            output: "",
            logs: "",
            failures: [Explain.unfinished(status, raw)]
          }
        end)

    done = Map.has_key?(by_type, "done")
    general = by_type |> Map.get("done", [%{}]) |> hd() |> Map.get("general_output", "")

    counts = %{
      total: length(tests),
      passed: Enum.count(tests, &(&1.status == "passed")),
      failed: Enum.count(tests, &(&1.status not in ["passed", "skipped"]))
    }

    any_test_timeout =
      Enum.any?(tests, fn t ->
        t.status == "timeout" or Enum.any?(t.failures, &(&1["kind"] == "timeout"))
      end)

    status =
      cond do
        raw.memory_exceeded -> "memory"
        raw.timed_out or any_test_timeout -> "timeout"
        compile_errors != [] -> "compile_error"
        not done -> "crashed"
        counts.failed > 0 or module_failures != [] -> "failed"
        counts.total == 0 and Keyword.get(opts, :require_tests, true) -> "failed"
        true -> "passed"
      end

    %{
      status: status,
      headline: Explain.headline(status, counts, raw),
      summary: counts,
      tests: tests,
      compile_errors: compile_errors,
      warnings: warnings,
      module_failures: module_failures,
      output: general,
      raw_output: if(status in ["crashed", "memory", "timeout", "compile_error"], do: raw.output, else: ""),
      elapsed_ms: raw.elapsed_ms
    }
  end

  defp test_entry(ev) do
    %{
      id: ev["id"],
      name: ev["name"],
      describe: ev["describe"],
      file: ev["file"],
      status: ev["status"],
      duration_ms: ev["duration_ms"],
      output: ev["output"] || "",
      logs: ev["logs"] || "",
      failures: Enum.map(ev["failures"] || [], &Explain.failure/1)
    }
  end

  # El compilador agrega "cannot compile module X (errors have been logged)";
  # si ya tenemos los errores concretos, ese mensaje no aporta.
  defp clean_diagnostics(diags) do
    {generic, specific} =
      Enum.split_with(diags, &String.contains?(&1["message"] || "", "errors have been logged"))

    if specific == [], do: generic, else: specific
  end
end
