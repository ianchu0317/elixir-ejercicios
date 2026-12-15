defmodule PingWsServer do
  defmodule Handler do
    @behaviour :cowboy_websocket

    @impl true
    def init(req, opts) do
      # Completar upgrade a :cowboy_websocket
      {:ok, req, opts}
    end

    @impl true
    def websocket_init(state), do: {:ok, state}

    @impl true
    def websocket_handle({:text, _msg}, state) do
      # Completar respuestas para "ping", "echo:" <> rest y otros mensajes
      {:ok, state}
    end

    @impl true
    def websocket_info(_info, state), do: {:ok, state}
  end

  def start(listener_ref, port) do
    {:ok, _} = Application.ensure_all_started(:cowboy)
    _ = {listener_ref, port}
    :todo
  end

  def stop(listener_ref), do: :cowboy.stop_listener(listener_ref)
end
