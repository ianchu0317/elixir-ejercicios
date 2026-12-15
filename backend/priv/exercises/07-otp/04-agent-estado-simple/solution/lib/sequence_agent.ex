defmodule SequenceAgent do
  def start_link(start_at \\ 1) do
    Agent.start_link(fn -> start_at end)
  end

  def current(agent) do
    Agent.get(agent, & &1)
  end

  def next(agent) do
    Agent.get_and_update(agent, fn n -> {n, n + 1} end)
  end

  def skip(agent, n) when n > 0 do
    Agent.update(agent, &(&1 + n))
  end
end
