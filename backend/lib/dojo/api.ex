defmodule Dojo.Api do
  @moduledoc "Endpoints JSON bajo /api."
  use Plug.Router

  alias Dojo.{Catalog, Progress, Runner}
  alias Dojo.Catalog.Exercise

  plug :match
  plug Plug.Parsers, parsers: [:json], json_decoder: Jason, length: 20_000_000
  plug :dispatch

  get "/health" do
    json(conn, 200, %{ok: true})
  end

  get "/modules" do
    json(conn, 200, Progress.summary())
  end

  get "/modules/:id" do
    case Catalog.get_module(id) do
      nil ->
        not_found(conn)

      m ->
        progress = Progress.all()
        revealed = Progress.revealed_questions()

        json(conn, 200, %{
          id: m.id,
          title: m.title,
          summary: m.summary,
          readings: m.readings,
          theory: m.theory,
          exercises:
            Enum.map(m.exercises, fn ex ->
              %{id: ex.id, title: ex.title, type: ex.type, status: Progress.status_of(progress, ex.id)}
            end),
          questions: Enum.map(m.questions, &Map.put(&1, :revealed, MapSet.member?(revealed, &1.id)))
        })
    end
  end

  get "/exercises/:mod/:slug" do
    with_exercise(conn, mod, slug, fn ex -> json(conn, 200, exercise_view(ex)) end)
  end

  put "/exercises/:mod/:slug/files" do
    with_exercise(conn, mod, slug, fn ex ->
      p = Progress.save_files(ex, files_param(conn))
      json(conn, 200, %{progress: progress_view(ex, p)})
    end)
  end

  post "/exercises/:mod/:slug/run" do
    with_exercise(conn, mod, slug, fn ex ->
      files = files_param(conn)
      Progress.save_files(ex, files)
      current = Progress.get(ex.id)
      result = Runner.run_exercise(ex, merged_files(ex, current), stages_passed: current.stages_passed)
      p = Progress.record_attempt(ex, result)
      json(conn, 200, %{result: result, progress: progress_view(ex, p), attempts: Progress.attempts(ex.id)})
    end)
  end

  post "/exercises/:mod/:slug/reset" do
    with_exercise(conn, mod, slug, fn ex ->
      Progress.reset_code(ex)
      json(conn, 200, exercise_view(ex))
    end)
  end

  post "/exercises/:mod/:slug/hints/next" do
    with_exercise(conn, mod, slug, fn ex ->
      p = Progress.next_hint(ex)
      json(conn, 200, %{hints: Enum.take(ex.hints, p.hints_used), progress: progress_view(ex, p)})
    end)
  end

  post "/exercises/:mod/:slug/solution" do
    with_exercise(conn, mod, slug, fn ex ->
      case Progress.reveal_solution(ex, conn.body_params["confirm"] == true) do
        {:ok, p} ->
          json(conn, 200, %{solution: Exercise.reference_solution(ex), progress: progress_view(ex, p)})

        {:error, :locked} ->
          json(conn, 403, %{error: "La solución todavía está bloqueada. Confirmá que querés verla."})
      end
    end)
  end

  post "/questions/:mod/:q/reveal" do
    Progress.reveal_question("#{mod}/#{q}")
    json(conn, 200, %{ok: true})
  end

  get "/progress/export" do
    conn
    |> put_resp_header("content-disposition", ~s(attachment; filename="progreso-elixir-dojo.json"))
    |> json(200, Progress.export())
  end

  post "/progress/import" do
    case Progress.import(conn.body_params) do
      {:ok, n} -> json(conn, 200, %{ok: true, imported: n})
      {:error, msg} -> json(conn, 422, %{error: to_string(msg)})
    end
  end

  post "/progress/reset" do
    if conn.body_params["confirm"] == true do
      {:ok, _} = Progress.reset_all()
      json(conn, 200, %{ok: true})
    else
      json(conn, 422, %{error: "Falta confirmar el borrado."})
    end
  end

  match _ do
    not_found(conn)
  end

  # --- vistas ----------------------------------------------------------------

  defp exercise_view(ex) do
    p = Progress.get(ex.id)
    saved = p.files || %{}
    {prev, next} = Catalog.neighbors(ex.id)

    %{
      id: ex.id,
      module_id: ex.module_id,
      module_title: Catalog.get_module(ex.module_id).title,
      title: ex.title,
      type: ex.type,
      statement: ex.statement,
      files:
        Enum.map(Exercise.visible_files(ex), fn f ->
          Map.merge(f, %{initial: f.content, content: if(f.readonly, do: f.content, else: Map.get(saved, f.path, f.content))})
        end),
      visible_tests:
        if(ex.show_tests,
          do: ex.tests |> Enum.sort() |> Enum.map(fn {path, c} -> %{path: "test/" <> path, content: c} end),
          else: []
        ),
      hints_total: length(ex.hints),
      hints: Enum.take(ex.hints, p.hints_used),
      stages: Enum.map(ex.stages, &Map.take(&1, [:id, :title])),
      bugs_total: length(ex.bugs),
      progress: progress_view(ex, p),
      solution: if(p.solution_viewed_at, do: Exercise.reference_solution(ex)),
      attempts: Progress.attempts(ex.id),
      prev: prev,
      next: next
    }
  end

  defp progress_view(_ex, p) do
    Map.merge(Map.drop(p, [:files]), %{
      solution_unlocked: p.solution_viewed_at != nil or p.failed_attempts >= Progress.solution_unlock_after(),
      unlock_after: Progress.solution_unlock_after()
    })
  end

  # --- helpers ---------------------------------------------------------------

  defp merged_files(ex, p), do: Map.merge(ex.starter, p.files || %{})

  defp files_param(conn) do
    case conn.body_params["files"] do
      files when is_map(files) -> files |> Enum.filter(fn {k, v} -> is_binary(k) and is_binary(v) end) |> Map.new()
      _ -> %{}
    end
  end

  defp with_exercise(conn, mod, slug, fun) do
    case Catalog.get_exercise("#{mod}/#{slug}") do
      nil -> not_found(conn)
      ex -> fun.(ex)
    end
  end

  defp not_found(conn), do: json(conn, 404, %{error: "No encontrado"})

  defp json(conn, status, body) do
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(status, Jason.encode!(body))
  end
end
