defmodule RecursionTrace do
  def run do
    countdown_after(3)
    IO.inspect(acc_steps([2, 3, 4], 1))
  end

  defp countdown_after(0), do: :done

  defp countdown_after(n) do
    countdown_after(n - 1)
    IO.inspect(n)
  end

  defp acc_steps([], acc), do: acc
  defp acc_steps([h | t], acc), do: acc_steps(t, acc * h)
end
