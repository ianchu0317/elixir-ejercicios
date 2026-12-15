defmodule HigherOrderTest do
  use ExUnit.Case

  test "apply_twice encadena dos llamadas a la función recibida" do
    assert HigherOrder.apply_twice(3, &(&1 * 2)) == 12
    assert HigherOrder.apply_twice("hi", &(&1 <> "!")) == "hi!!"
  end

  test "discount_fn devuelve un closure que recuerda el porcentaje" do
    twenty_off = HigherOrder.discount_fn(20)
    half_off = HigherOrder.discount_fn(50)

    assert twenty_off.(1000) == 800
    assert half_off.(1000) == 500
  end
end
