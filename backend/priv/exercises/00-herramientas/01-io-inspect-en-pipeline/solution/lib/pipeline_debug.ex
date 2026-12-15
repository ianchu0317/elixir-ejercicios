defmodule PipelineDebug do
  def run do
    total =
      [1, 2, 3, 4]
      |> Enum.filter(&(rem(&1, 2) == 0))
      |> IO.inspect(label: "pares")
      |> Enum.map(&(&1 * 2))
      |> IO.inspect(label: "dobles")
      |> Enum.sum()

    IO.inspect(total)
  end
end
