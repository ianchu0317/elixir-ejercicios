defmodule MatchPinDemo do
  def run do
    x = 10
    snapshot = {x, x}
    x = 99

    tag = :paid
    {^tag, _, amount} = {:paid, :ignored, 450}
    [first | tail] = [x, amount]

    IO.inspect(snapshot)
    IO.inspect(amount)
    IO.inspect(first)
    IO.inspect(tail)
  end
end
