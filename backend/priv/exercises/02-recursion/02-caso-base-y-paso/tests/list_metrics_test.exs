defmodule ListMetricsTest do
  use ExUnit.Case

  test "sum_pairs suma ambos componentes de cada tupla" do
    assert ListMetrics.sum_pairs([]) == 0
    assert ListMetrics.sum_pairs([{1, 2}, {10, 5}, {-3, 3}]) == 18
  end

  test "count_adults cuenta solo personas con 18 años o más" do
    people = [%{name: "Ana", age: 18}, %{name: "Beto", age: 15}, %{name: "Sol", age: 31}]
    assert ListMetrics.count_adults([]) == 0
    assert ListMetrics.count_adults(people) == 2
  end
end
