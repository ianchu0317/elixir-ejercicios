defmodule Dojo.Progress do
  @moduledoc """
  Reglas del progreso del alumno: estado de cada ejercicio, autoguardado,
  intentos, pistas, desbloqueo de la solución, preguntas y export/import.
  """

  alias Dojo.{Catalog, Store}
  alias Dojo.Catalog.Exercise

  @solution_unlock_after 3
  @export_version 1

  def solution_unlock_after, do: @solution_unlock_after

  # --- lectura ---------------------------------------------------------------

  def get(exercise_id) do
    case Store.query("SELECT * FROM exercise_progress WHERE exercise_id = ?", [exercise_id]) do
      [row] -> decode(row)
      [] -> default(exercise_id)
    end
  end

  def all do
    Store.query("SELECT * FROM exercise_progress") |> Map.new(&{&1["exercise_id"], decode(&1)})
  end

  def attempts(exercise_id, limit \\ 20) do
    "SELECT * FROM attempts WHERE exercise_id = ? ORDER BY id DESC LIMIT ?"
    |> Store.query([exercise_id, limit])
    |> Enum.map(fn a ->
      %{id: a["id"], at: a["at"], passed: a["passed"] == 1, status: a["status"], summary: Jason.decode!(a["summary_json"])}
    end)
  end

  def revealed_questions do
    Store.query("SELECT question_id FROM question_reveals") |> MapSet.new(& &1["question_id"])
  end

  @doc "Resumen por módulo y global: resueltos / totales."
  def summary do
    progress = all()

    modules =
      Enum.map(Catalog.modules(), fn m ->
        solved = Enum.count(m.exercises, &(status_of(progress, &1.id) == "solved"))
        started = Enum.count(m.exercises, &(status_of(progress, &1.id) == "in_progress"))
        %{id: m.id, title: m.title, total: length(m.exercises), solved: solved, in_progress: started}
      end)

    %{
      modules: modules,
      total: modules |> Enum.map(& &1.total) |> Enum.sum(),
      solved: modules |> Enum.map(& &1.solved) |> Enum.sum()
    }
  end

  def status_of(progress, id), do: progress |> Map.get(id, %{status: "pending"}) |> Map.get(:status)

  # --- escritura -------------------------------------------------------------

  @doc "Autoguardado del código. Solo acepta rutas editables del ejercicio."
  def save_files(%Exercise{} = ex, files) when is_map(files) do
    files = Map.take(files, Exercise.editable_paths(ex))
    current = get(ex.id)
    status = if current.status == "pending", do: "in_progress", else: current.status
    upsert(ex.id, %{current | files: Map.merge(current.files || %{}, files), status: status})
  end

  @doc "Registra un intento a partir del resultado del runner."
  def record_attempt(%Exercise{} = ex, result) do
    current = get(ex.id)
    passed = result.status == "passed"
    now = now()

    progress = %{
      current
      | attempts_count: current.attempts_count + 1,
        failed_attempts: if(passed or result.status == "stage_passed", do: current.failed_attempts, else: current.failed_attempts + 1),
        stages_passed: max(current.stages_passed, Map.get(result, :stages_passed, 0)),
        status: if(passed or current.status == "solved", do: "solved", else: "in_progress"),
        solved_at: current.solved_at || if(passed, do: now)
    }

    summary =
      %{
        headline: result.headline,
        summary: result.summary,
        stages_passed: Map.get(result, :stages_passed)
      }

    {:ok, _} =
      Store.transaction(fn q ->
        q.("INSERT INTO attempts (exercise_id, at, passed, status, summary_json) VALUES (?, ?, ?, ?, ?)", [
          ex.id,
          now,
          if(passed, do: 1, else: 0),
          result.status,
          Jason.encode!(summary)
        ])
      end)

    upsert(ex.id, progress)
  end

  def next_hint(%Exercise{} = ex) do
    current = get(ex.id)
    used = min(current.hints_used + 1, length(ex.hints))
    status = if current.status == "pending", do: "in_progress", else: current.status
    upsert(ex.id, %{current | hints_used: used, status: status})
  end

  @doc "La solución se habilita tras 3 intentos fallidos o con confirmación explícita."
  def reveal_solution(%Exercise{} = ex, confirmed?) do
    current = get(ex.id)

    cond do
      current.solution_viewed_at != nil ->
        {:ok, current}

      confirmed? or current.failed_attempts >= @solution_unlock_after ->
        {:ok, upsert(ex.id, %{current | solution_viewed_at: now()})}

      true ->
        {:error, :locked}
    end
  end

  @doc "Restaura el código inicial (conserva historial, pistas y estado)."
  def reset_code(%Exercise{} = ex) do
    current = get(ex.id)
    upsert(ex.id, %{current | files: nil})
  end

  def reveal_question(question_id) do
    Store.query("INSERT OR IGNORE INTO question_reveals (question_id, revealed_at) VALUES (?, ?)", [question_id, now()])
    :ok
  end

  # --- export / import / reset ----------------------------------------------

  def export do
    %{
      format: "dojo-progress",
      version: @export_version,
      exported_at: now(),
      exercise_progress: Store.query("SELECT * FROM exercise_progress"),
      attempts: Store.query("SELECT * FROM attempts ORDER BY id"),
      question_reveals: Store.query("SELECT * FROM question_reveals")
    }
  end

  def import(%{"format" => "dojo-progress", "version" => @export_version} = data) do
    with {:ok, progress} <- list_of_maps(data, "exercise_progress"),
         {:ok, attempts} <- list_of_maps(data, "attempts"),
         {:ok, reveals} <- list_of_maps(data, "question_reveals") do
      Store.transaction(fn q ->
        q.("DELETE FROM exercise_progress", [])
        q.("DELETE FROM attempts", [])
        q.("DELETE FROM question_reveals", [])

        for p <- progress do
          q.(
            """
            INSERT INTO exercise_progress (exercise_id, status, files_json, hints_used, failed_attempts,
              attempts_count, stages_passed, solution_viewed_at, solved_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            [
              Map.fetch!(p, "exercise_id"),
              p["status"] || "pending",
              p["files_json"],
              p["hints_used"] || 0,
              p["failed_attempts"] || 0,
              p["attempts_count"] || 0,
              p["stages_passed"] || 0,
              p["solution_viewed_at"],
              p["solved_at"],
              p["updated_at"] || now()
            ]
          )
        end

        for a <- attempts do
          q.("INSERT INTO attempts (exercise_id, at, passed, status, summary_json) VALUES (?, ?, ?, ?, ?)", [
            Map.fetch!(a, "exercise_id"),
            a["at"] || now(),
            a["passed"] || 0,
            a["status"] || "failed",
            a["summary_json"] || "{}"
          ])
        end

        for r <- reveals do
          q.("INSERT INTO question_reveals (question_id, revealed_at) VALUES (?, ?)", [
            Map.fetch!(r, "question_id"),
            r["revealed_at"] || now()
          ])
        end

        length(progress)
      end)
    end
  end

  def import(_), do: {:error, "El archivo no es un export válido de progreso (format/version)."}

  def reset_all do
    Store.transaction(fn q ->
      q.("DELETE FROM exercise_progress", [])
      q.("DELETE FROM attempts", [])
      q.("DELETE FROM question_reveals", [])
      :ok
    end)
  end

  # --- internos --------------------------------------------------------------

  defp list_of_maps(data, key) do
    case Map.get(data, key, []) do
      list when is_list(list) -> if Enum.all?(list, &is_map/1), do: {:ok, list}, else: {:error, "#{key} inválido"}
      _ -> {:error, "#{key} inválido"}
    end
  end

  defp default(id) do
    %{
      exercise_id: id,
      status: "pending",
      files: nil,
      hints_used: 0,
      failed_attempts: 0,
      attempts_count: 0,
      stages_passed: 0,
      solution_viewed_at: nil,
      solved_at: nil,
      updated_at: nil
    }
  end

  defp decode(row) do
    %{
      exercise_id: row["exercise_id"],
      status: row["status"],
      files: row["files_json"] && Jason.decode!(row["files_json"]),
      hints_used: row["hints_used"],
      failed_attempts: row["failed_attempts"],
      attempts_count: row["attempts_count"],
      stages_passed: row["stages_passed"],
      solution_viewed_at: row["solution_viewed_at"],
      solved_at: row["solved_at"],
      updated_at: row["updated_at"]
    }
  end

  defp upsert(id, p) do
    Store.query(
      """
      INSERT INTO exercise_progress (exercise_id, status, files_json, hints_used, failed_attempts,
        attempts_count, stages_passed, solution_viewed_at, solved_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(exercise_id) DO UPDATE SET
        status = excluded.status, files_json = excluded.files_json, hints_used = excluded.hints_used,
        failed_attempts = excluded.failed_attempts, attempts_count = excluded.attempts_count,
        stages_passed = excluded.stages_passed, solution_viewed_at = excluded.solution_viewed_at,
        solved_at = excluded.solved_at, updated_at = excluded.updated_at
      """,
      [
        id,
        p.status,
        p.files && Jason.encode!(p.files),
        p.hints_used,
        p.failed_attempts,
        p.attempts_count,
        p.stages_passed,
        p.solution_viewed_at,
        p.solved_at,
        now()
      ]
    )

    get(id)
  end

  defp now, do: DateTime.utc_now() |> DateTime.truncate(:second) |> DateTime.to_iso8601()
end
