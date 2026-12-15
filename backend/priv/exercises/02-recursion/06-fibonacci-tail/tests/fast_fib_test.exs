defmodule FastFibTest do
  use ExUnit.Case

  test "casos base y primeros valores" do
    assert FastFib.fib(0) == 0
    assert FastFib.fib(1) == 1
    assert FastFib.fib(2) == 1
    assert FastFib.fib(10) == 55
  end

  test "calcula fib(70) instantáneamente gracias a tail recursion" do
    assert FastFib.fib(70) == 190_392_490_709_135
  end
end
