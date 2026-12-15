defmodule PriceAggregatorTest do
  use ExUnit.Case

  test "consulta en paralelo, descarta los lentos y elige el menor precio" do
    providers = [
      {:north, fn -> Process.sleep(80); 1500 end},
      {:south, fn -> Process.sleep(80); 1100 end},
      {:east, fn -> Process.sleep(80); 1300 end},
      {:hung, fn -> Process.sleep(2_000); 100 end}
    ]

    t0 = System.monotonic_time(:millisecond)
    assert PriceAggregator.best_quote(providers, 160) == {:ok, {:south, 1100}}
    assert System.monotonic_time(:millisecond) - t0 < 260
  end

  test "devuelve {:error, :no_quotes} si todos expiran" do
    providers = [{:a, fn -> Process.sleep(500); 10 end}]
    assert PriceAggregator.best_quote(providers, 40) == {:error, :no_quotes}
  end
end
