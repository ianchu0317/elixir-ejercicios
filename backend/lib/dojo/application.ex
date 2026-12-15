defmodule Dojo.Application do
  @moduledoc false
  use Application
  require Logger

  @impl true
  def start(_type, _args) do
    children =
      [
        {Task.Supervisor, name: Dojo.RunnerTasks},
        Dojo.Runner.Pool,
        Dojo.Catalog,
        Dojo.Store,
        {Plug.Cowboy, scheme: :http, plug: Dojo.Router, options: [port: Dojo.Config.port(), ip: {0, 0, 0, 0}]}
      ]

    Logger.info("Elixir Dojo escuchando en el puerto #{Dojo.Config.port()}")
    Supervisor.start_link(children, strategy: :one_for_one, name: Dojo.Supervisor)
  end
end
