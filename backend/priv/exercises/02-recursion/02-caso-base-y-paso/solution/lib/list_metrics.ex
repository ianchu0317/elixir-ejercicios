defmodule ListMetrics do
  def sum_pairs([]), do: 0
  def sum_pairs([{a, b} | rest]), do: a + b + sum_pairs(rest)

  def count_adults([]), do: 0
  def count_adults([%{age: age} | rest]) when age >= 18, do: 1 + count_adults(rest)
  def count_adults([_person | rest]), do: count_adults(rest)
end
