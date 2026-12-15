defmodule SelectiveMailboxDemo do
  def run do
    send(self(), {:normal, :first})
    send(self(), {:priority, :urgent})
    send(self(), {:normal, :second})

    picked =
      receive do
        {:priority, msg} -> msg
      end

    {:message_queue_len, remaining} = Process.info(self(), :message_queue_len)

    next =
      receive do
        any -> any
      end

    IO.inspect(picked)
    IO.inspect(remaining)
    IO.inspect(next)
  end
end
