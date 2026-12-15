defmodule TailRewrites do
  def reverse(list), do: do_reverse(list, [])

  defp do_reverse([], _acc), do: :todo
  defp do_reverse([_h | _t], _acc), do: :todo

  def count_even(list), do: do_count_even(list, 0)

  defp do_count_even([], _acc), do: :todo
  defp do_count_even([_h | _t], _acc), do: :todo
end
