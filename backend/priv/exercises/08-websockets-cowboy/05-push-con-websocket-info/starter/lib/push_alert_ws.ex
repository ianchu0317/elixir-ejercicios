defmodule PushAlertWs do
  def start(_ref, _port, _notify_pid) do
    :todo
  end

  def stop(ref), do: :cowboy.stop_listener(ref)

  def push(_ws_pid, _alert_text) do
    :todo
  end

  def kick(_ws_pid) do
    :todo
  end
end
