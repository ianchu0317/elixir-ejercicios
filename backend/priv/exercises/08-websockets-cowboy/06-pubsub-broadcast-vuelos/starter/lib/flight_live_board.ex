defmodule FlightLiveBoard do
  def start_link(_opts) do
    :todo
  end

  def stop(listener_ref), do: :cowboy.stop_listener(listener_ref)

  def update_flight(_board_name, _code, _new_status) do
    :todo
  end

  def get_status(_board_name, _code) do
    :todo
  end
end
