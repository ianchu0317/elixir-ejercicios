defmodule Dojo.Router do
  @moduledoc "Router principal: /api y archivos estáticos del frontend (SPA)."
  use Plug.Router
  use Plug.ErrorHandler
  require Logger

  plug Plug.Logger, log: :debug

  plug Plug.Static,
    at: "/",
    from: {__MODULE__, :static_dir, []},
    only: ~w(assets favicon.svg index.html)

  plug :match
  plug :dispatch

  def static_dir, do: Dojo.Config.static_dir()

  forward "/api", to: Dojo.Api

  # Cualquier otra ruta GET devuelve index.html (ruteo del lado del cliente).
  get _ do
    index = Path.join(static_dir(), "index.html")

    if File.exists?(index) do
      conn |> put_resp_content_type("text/html") |> send_file(200, index)
    else
      send_resp(conn, 503, "Frontend no compilado. Ejecutá `npm run build` en frontend/ o usá docker compose.")
    end
  end

  match _ do
    send_resp(conn, 404, "No encontrado")
  end

  @impl Plug.ErrorHandler
  def handle_errors(conn, %{kind: kind, reason: reason, stack: stack}) do
    Logger.error(Exception.format(kind, reason, stack))

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(conn.status, Jason.encode!(%{error: "Error interno del servidor. Mirá los logs del contenedor."}))
  end
end
