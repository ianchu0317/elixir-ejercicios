defmodule TailRewrites do
  def reverse(list), do: do_reverse(list, [])

  defp do_reverse([], acc), do: acc
  defp do_reverse([h | t], acc), do: do_reverse(t, [h | acc])

  def count_even(list), do: do_count_even(list, 0)

  defp do_count_even([], acc), do: acc
  defp do_count_even([h | t], acc) when rem(h, 2) == 0, do: do_count_even(t, acc + 1)
  defp do_count_even([_h | t], acc), do: do_count_even(t, acc)
end
