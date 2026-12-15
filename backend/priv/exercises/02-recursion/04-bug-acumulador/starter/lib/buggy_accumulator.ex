defmodule BuggyAccumulator do
  def sum(list), do: do_sum(list, 1)

  defp do_sum([], acc), do: acc
  defp do_sum([h | t], acc), do: do_sum(t, acc + h)

  def double_all(list), do: do_double(list, [])

  defp do_double([], acc), do: acc
  defp do_double([h | t], acc), do: do_double(t, [h * 2 | acc])
end
