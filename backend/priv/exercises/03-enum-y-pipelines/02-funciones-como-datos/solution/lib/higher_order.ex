defmodule HigherOrder do
  def apply_twice(x, fun) do
    fun.(fun.(x))
  end

  def discount_fn(percent) do
    fn price -> round(price * (100 - percent) / 100) end
  end
end
