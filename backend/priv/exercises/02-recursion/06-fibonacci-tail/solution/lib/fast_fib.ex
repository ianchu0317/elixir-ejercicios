defmodule FastFib do
  def fib(n) when is_integer(n) and n >= 0 do
    do_fib(n, 0, 1)
  end

  defp do_fib(0, a, _b), do: a
  defp do_fib(n, a, b), do: do_fib(n - 1, b, a + b)
end
