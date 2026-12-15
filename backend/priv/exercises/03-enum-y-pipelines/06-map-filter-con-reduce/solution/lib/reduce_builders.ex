defmodule ReduceBuilders do
  def map_via_reduce(list, fun) do
    list
    |> Enum.reduce([], fn x, acc -> [fun.(x) | acc] end)
    |> Enum.reverse()
  end

  def filter_via_reduce(list, pred) do
    list
    |> Enum.reduce([], fn x, acc -> if pred.(x), do: [x | acc], else: acc end)
    |> Enum.reverse()
  end
end
