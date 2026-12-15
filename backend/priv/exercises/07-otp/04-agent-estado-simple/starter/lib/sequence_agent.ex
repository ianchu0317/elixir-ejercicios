defmodule SequenceAgent do
  def start_link(start_at \\ 1) do
    Agent.start_link(fn -> start_at end)
  end

  def current(agent) do
    _ = agent
    :todo
  end

  def next(agent) do
    _ = agent
    :todo
  end

  def skip(agent, n) when n > 0 do
    _ = {agent, n}
    :todo
  end
end
