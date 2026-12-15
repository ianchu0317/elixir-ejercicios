defmodule RecursiveListsTest do
  use ExUnit.Case

  test "my_map transforma cada elemento manteniendo el orden" do
    assert RecursiveLists.my_map([], fn x -> x * 2 end) == []
    assert RecursiveLists.my_map([1, 2, 3], fn x -> x * 10 end) == [10, 20, 30]
  end

  test "my_filter conserva solo los que cumplen el predicado en orden" do
    assert RecursiveLists.my_filter([], fn _ -> true end) == []
    assert RecursiveLists.my_filter([1, 2, 3, 4, 5], fn x -> rem(x, 2) == 1 end) == [1, 3, 5]
  end
end
