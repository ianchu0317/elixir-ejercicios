defmodule ReduceBuildersTest do
  use ExUnit.Case

  test "map_via_reduce transforma conservando el orden" do
    assert ReduceBuilders.map_via_reduce([], &(&1 + 1)) == []
    assert ReduceBuilders.map_via_reduce([1, 2, 3], &(&1 * 3)) == [3, 6, 9]
  end

  test "filter_via_reduce filtra conservando el orden" do
    assert ReduceBuilders.filter_via_reduce([10, 15, 20, 25], &(rem(&1, 10) == 0)) == [10, 20]
  end
end
