defmodule DojoRunner.Formatter do
  @moduledoc """
  Formatter de ExUnit que emite cada resultado como evento JSON.

  Por test: nombre, describe, archivo, estado, duración, salida capturada
  (IO.puts / IO.inspect y logs) y, si falló, una descripción estructurada del
  error para que la plataforma la traduzca a un mensaje legible.
  """
  use GenServer

  alias DojoRunner.{Events, IOCollector}

  @impl true
  def init(_opts) do
    {:ok, %{collector: Application.get_env(:dojo_runner, :collector), counts: %{passed: 0, failed: 0, skipped: 0}}}
  end

  @impl true
  def handle_cast({:test_started, test}, state) do
    key = key(test)
    if state.collector, do: IOCollector.set_current(state.collector, key)
    Events.emit(%{event: "test_started", id: key, name: name(test), describe: test.tags[:describe], file: file(test)})
    {:noreply, state}
  end

  def handle_cast({:test_finished, test}, state) do
    key = key(test)
    output = if state.collector, do: IOCollector.take(state.collector, key), else: ""

    {status, failures} =
      case test.state do
        nil -> {"passed", []}
        {:failed, failures} -> {"failed", Enum.map(failures, &failure(test, &1))}
        {:invalid, mod} -> {"failed", [%{kind: "invalid", message: "falló el setup_all de #{inspect(mod.name)}"}]}
        {:skipped, _} -> {"skipped", []}
        {:excluded, _} -> {"skipped", []}
        other -> {"failed", [%{kind: "unknown", message: inspect(other)}]}
      end

    Events.emit(%{
      event: "test_finished",
      id: key,
      name: name(test),
      describe: test.tags[:describe],
      file: file(test),
      line: test.tags[:line],
      status: status,
      duration_ms: div(test.time, 1000),
      output: output,
      logs: test.logs || "",
      failures: failures
    })

    counts = Map.update!(state.counts, String.to_existing_atom(status), &(&1 + 1))
    {:noreply, %{state | counts: counts}}
  end

  def handle_cast({:module_finished, %{state: {:failed, failures}} = mod}, state) do
    Events.emit(%{
      event: "module_failed",
      module: inspect(mod.name),
      failures: Enum.map(failures, &failure(nil, &1))
    })

    {:noreply, state}
  end

  def handle_cast({:suite_finished, _times}, state) do
    Events.emit(Map.put(state.counts, :event, "suite_finished"))
    {:noreply, state}
  end

  def handle_cast(_event, state), do: {:noreply, state}

  # --- helpers -------------------------------------------------------------

  defp key(test), do: "#{inspect(test.module)}::#{test.name}"

  defp name(test) do
    full = test.name |> Atom.to_string() |> String.replace_prefix("test ", "")

    case test.tags[:describe] do
      nil -> full
      d -> String.replace_prefix(full, d <> " ", "")
    end
  end

  defp file(test) do
    case test.tags[:file] do
      nil -> nil
      f -> Path.relative_to(f, File.cwd!())
    end
  end

  defp failure(test, {kind, reason, stack}) do
    raw = raw(test, kind, reason, stack)

    {reason, stack} =
      if kind == :error, do: Exception.blame(:error, reason, stack), else: {reason, stack}

    base = %{location: location(stack), stacktrace: format_stack(stack), raw: raw}

    Map.merge(base, details(kind, reason))
  end

  defp details(:error, %ExUnit.AssertionError{} = e) do
    %{
      kind: "assertion",
      exception: "ExUnit.AssertionError",
      message: e.message,
      expr: meaningful(e.expr, &Macro.to_string/1),
      left: meaningful(e.left, &inspect_value/1),
      right: meaningful(e.right, &inspect_value/1)
    }
  end

  defp details(:error, %ExUnit.TimeoutError{} = e) do
    %{kind: "timeout", exception: "ExUnit.TimeoutError", message: Exception.message(e)}
  end

  defp details(:error, exception) when is_exception(exception) do
    %{kind: "error", exception: inspect(exception.__struct__), message: safe_message(exception)}
  end

  defp details(:error, other), do: %{kind: "error", exception: nil, message: inspect_value(other)}

  defp details(:exit, reason) do
    %{kind: "exit", exception: nil, message: Exception.format_exit(reason), reason: inspect_value(reason)}
  end

  defp details(:throw, value), do: %{kind: "throw", exception: nil, message: inspect_value(value)}

  defp details(kind, reason), do: %{kind: to_string(kind), exception: nil, message: inspect_value(reason)}

  defp safe_message(exception) do
    Exception.message(exception)
  rescue
    _ -> inspect(exception)
  end

  defp meaningful(:ex_unit_no_meaningful_value, _), do: nil
  defp meaningful(value, fun), do: fun.(value)

  defp inspect_value(v), do: inspect(v, pretty: true, limit: 50, printable_limit: 1000, width: 80)

  defp location(stack) do
    cwd = File.cwd!()

    Enum.find_value(stack, fn
      {_m, _f, _a, opts} ->
        file = opts[:file] && to_string(opts[:file])

        if file && (String.starts_with?(file, "lib/") or String.starts_with?(file, "test/") or
                      String.starts_with?(file, cwd)) do
          %{file: Path.relative_to(file, cwd), line: opts[:line]}
        end

      _ ->
        nil
    end)
  end

  defp format_stack(stack) do
    stack |> Enum.take(8) |> Exception.format_stacktrace()
  rescue
    _ -> ""
  end

  defp raw(nil, kind, reason, stack), do: Exception.format(kind, reason, stack)

  defp raw(test, kind, reason, stack) do
    ExUnit.Formatter.format_test_failure(test, [{kind, reason, stack}], 1, 100, fn
      :diff_enabled?, _ -> false
      _, msg -> msg
    end)
  rescue
    _ -> Exception.format(kind, reason, stack)
  end
end
