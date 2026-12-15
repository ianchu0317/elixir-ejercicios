defmodule RecursiveLists do
  def my_map([], _fun), do: []
  def my_map([h | t], fun), do: [fun.(h) | my_map(t, fun)]

  def my_filter([], _pred), do: []

  def my_filter([h | t], pred) do
    if pred.(h) do
      [h | my_filter(t, pred)]
    else
      my_filter(t, pred)
    end
  end
end
