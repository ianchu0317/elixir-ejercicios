defmodule Notifier do
  def notify_if_high(target_pid, sensor_id, value) do
    _ = {target_pid, sensor_id, value}
    :todo
  end
end
