defmodule TailRewritesTest do
  use ExUnit.Case

  test "reverse invierte listas chicas y grandes" do
    assert TailRewrites.reverse([]) == []
    assert TailRewrites.reverse([:a, :b, :c]) == [:c, :b, :a]
    big = Enum.to_list(1..50_000)
    assert hd(TailRewrites.reverse(big)) == 50_000
  end

  test "count_even cuenta pares incluyendo cero y negativos" do
    assert TailRewrites.count_even([]) == 0
    assert TailRewrites.count_even([0, 1, 2, -4, 7, 9]) == 3
  end
end
