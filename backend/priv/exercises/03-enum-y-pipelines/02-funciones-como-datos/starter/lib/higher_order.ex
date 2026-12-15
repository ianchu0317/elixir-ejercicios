defmodule HigherOrder do
  def apply_twice(x, fun) do
    _ = {x, fun}
    :todo
  end

  def discount_fn(percent) do
    _ = percent
    fn _price -> :todo end
  end
end
