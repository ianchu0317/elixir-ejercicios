defmodule BuggyAccumulatorTest do
  use ExUnit.Case

  test "sum devuelve 0 en vacío y la suma exacta en listas" do
    assert BuggyAccumulator.sum([]) == 0
    assert BuggyAccumulator.sum([10, -3, 8]) == 15
  end

  test "double_all preserva el orden original" do
    assert BuggyAccumulator.double_all([]) == []
    assert BuggyAccumulator.double_all([1, 2, 3, 4]) == [2, 4, 6, 8]
  end
end
