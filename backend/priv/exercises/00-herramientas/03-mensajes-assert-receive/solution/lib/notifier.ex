defmodule Notifier do
  def notify_if_high(target_pid, sensor_id, value) when value >= 80 do
    send(target_pid, {:alert, sensor_id, value})
    :sent
  end

  def notify_if_high(_target_pid, _sensor_id, _value), do: :ignored
end
