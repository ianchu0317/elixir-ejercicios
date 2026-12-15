defmodule Dojo.Config do
  @moduledoc "Configuración leída de variables de entorno (con valores por defecto para desarrollo)."

  def port, do: env_int("DOJO_PORT", 4000)
  def data_dir, do: System.get_env("DOJO_DATA_DIR", Path.expand("../data", File.cwd!()))
  def db_path, do: Path.join(data_dir(), "dojo.sqlite3")
  def exercises_dir, do: System.get_env("DOJO_EXERCISES_DIR", Application.app_dir(:dojo, "priv/exercises"))
  def static_dir, do: System.get_env("DOJO_STATIC_DIR", Path.expand("../frontend/dist", File.cwd!()))
  def sandbox_dir, do: System.get_env("DOJO_SANDBOX_DIR", Path.expand("../sandbox", File.cwd!()))
  def runs_dir, do: System.get_env("DOJO_RUNS_DIR", Path.join(System.tmp_dir!(), "dojo-runs"))

  @doc "Usuario del SO con el que corre el código del alumno (nil = mismo usuario que la plataforma)."
  def sandbox_user do
    case System.get_env("DOJO_SANDBOX_USER", "") do
      "" -> nil
      user -> user
    end
  end

  def max_concurrent_runs, do: env_int("DOJO_MAX_CONCURRENT_RUNS", 2)
  def default_timeout_ms, do: env_int("DOJO_DEFAULT_TIMEOUT_MS", 10_000)
  def default_memory_mb, do: env_int("DOJO_DEFAULT_MEMORY_MB", 256)
  def elixir_executable, do: System.find_executable("elixir") || "elixir"

  defp env_int(name, default) do
    case Integer.parse(System.get_env(name, "")) do
      {n, _} -> n
      :error -> default
    end
  end
end
