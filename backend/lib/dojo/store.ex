defmodule Dojo.Store do
  @moduledoc """
  Persistencia del progreso en SQLite (un único archivo en el volumen de datos).

  Un GenServer es dueño de la conexión: todas las escrituras quedan
  serializadas y no hay que preocuparse por accesos concurrentes al archivo.
  """
  use GenServer

  alias Exqlite.Sqlite3

  @migrations [
    """
    CREATE TABLE exercise_progress (
      exercise_id TEXT PRIMARY KEY,
      status TEXT NOT NULL DEFAULT 'pending',
      files_json TEXT,
      hints_used INTEGER NOT NULL DEFAULT 0,
      failed_attempts INTEGER NOT NULL DEFAULT 0,
      attempts_count INTEGER NOT NULL DEFAULT 0,
      stages_passed INTEGER NOT NULL DEFAULT 0,
      solution_viewed_at TEXT,
      solved_at TEXT,
      updated_at TEXT NOT NULL
    );
    CREATE TABLE attempts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      exercise_id TEXT NOT NULL,
      at TEXT NOT NULL,
      passed INTEGER NOT NULL,
      status TEXT NOT NULL,
      summary_json TEXT NOT NULL
    );
    CREATE INDEX attempts_exercise ON attempts(exercise_id, id);
    CREATE TABLE question_reveals (
      question_id TEXT PRIMARY KEY,
      revealed_at TEXT NOT NULL
    );
    """
  ]

  # --- API -------------------------------------------------------------------

  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "Ejecuta una consulta y devuelve las filas como lista de maps."
  def query(sql, params \\ []), do: GenServer.call(__MODULE__, {:query, sql, params})

  @doc "Ejecuta una función dentro de una transacción (en el proceso del Store)."
  def transaction(fun), do: GenServer.call(__MODULE__, {:transaction, fun})

  # --- callbacks -------------------------------------------------------------

  @impl true
  def init(opts) do
    path = Keyword.get(opts, :path, Dojo.Config.db_path())
    File.mkdir_p!(Path.dirname(path))
    {:ok, conn} = Sqlite3.open(path)
    :ok = Sqlite3.execute(conn, "PRAGMA journal_mode=WAL; PRAGMA foreign_keys=ON; PRAGMA busy_timeout=5000;")
    migrate!(conn)
    {:ok, conn}
  end

  @impl true
  def handle_call({:query, sql, params}, _from, conn) do
    {:reply, run(conn, sql, params), conn}
  end

  def handle_call({:transaction, fun}, _from, conn) do
    :ok = Sqlite3.execute(conn, "BEGIN")

    try do
      result = fun.(fn sql, params -> run(conn, sql, params) end)
      :ok = Sqlite3.execute(conn, "COMMIT")
      {:reply, {:ok, result}, conn}
    rescue
      e ->
        Sqlite3.execute(conn, "ROLLBACK")
        {:reply, {:error, Exception.message(e)}, conn}
    end
  end

  @impl true
  def terminate(_reason, conn), do: Sqlite3.close(conn)

  # --- internos --------------------------------------------------------------

  defp run(conn, sql, params) do
    {:ok, stmt} = Sqlite3.prepare(conn, sql)

    try do
      :ok = Sqlite3.bind(stmt, params)
      {:ok, columns} = Sqlite3.columns(conn, stmt)
      {:ok, rows} = Sqlite3.fetch_all(conn, stmt)
      Enum.map(rows, fn row -> columns |> Enum.zip(row) |> Map.new() end)
    after
      Sqlite3.release(conn, stmt)
    end
  end

  defp migrate!(conn) do
    :ok = Sqlite3.execute(conn, "CREATE TABLE IF NOT EXISTS schema_version (version INTEGER NOT NULL)")

    current =
      case run(conn, "SELECT MAX(version) AS v FROM schema_version", []) do
        [%{"v" => v}] when is_integer(v) -> v
        _ -> 0
      end

    @migrations
    |> Enum.with_index(1)
    |> Enum.drop(current)
    |> Enum.each(fn {sql, version} ->
      :ok = Sqlite3.execute(conn, "BEGIN")
      :ok = Sqlite3.execute(conn, sql)
      run(conn, "INSERT INTO schema_version (version) VALUES (?)", [version])
      :ok = Sqlite3.execute(conn, "COMMIT")
    end)
  end
end
