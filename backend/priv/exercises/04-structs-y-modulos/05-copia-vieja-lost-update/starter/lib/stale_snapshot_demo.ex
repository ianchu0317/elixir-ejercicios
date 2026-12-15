defmodule StaleSnapshotDemo do
  def buy_one(%{tickets: n} = inv) when n > 0, do: {:ok, %{inv | tickets: n - 1}}
  def buy_one(_inv), do: {:error, :sold_out}

  def run do
    initial_inventory = %{tickets: 1}

    ana_result = buy_one(initial_inventory)
    luis_result = buy_one(initial_inventory)

    IO.inspect(ana_result)
    IO.inspect(luis_result)
    IO.inspect(initial_inventory.tickets)
  end
end
