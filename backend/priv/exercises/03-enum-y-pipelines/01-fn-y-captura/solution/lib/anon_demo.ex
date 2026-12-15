defmodule AnonDemo do
  def run do
    tagger = fn
      {:ok, n} -> n * 2
      {:error, _} -> 0
    end

    calc = &(&1 * 10 + &2)

    IO.inspect(Enum.map([{:ok, 10}, {:error, :boom}, {:ok, 3}], tagger))
    IO.inspect(calc.(5, 3))
    IO.inspect(Enum.map(["otp", "beam"], &String.upcase/1))
  end
end
