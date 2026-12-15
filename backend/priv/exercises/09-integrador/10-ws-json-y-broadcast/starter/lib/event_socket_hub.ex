defmodule EventSocketHub do
  def start_link(_opts) do
    :todo
  end

  def stop(listener_ref), do: :cowboy.stop_listener(listener_ref)

  def broadcast_stock(_reg_name, _event_id, _available) do
    :todo
  end
end
