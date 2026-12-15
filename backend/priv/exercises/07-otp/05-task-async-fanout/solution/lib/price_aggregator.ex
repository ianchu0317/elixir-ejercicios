defmodule PriceAggregator do
  def best_quote(providers, timeout_ms \\ 500) do
    quotes =
      providers
      |> Task.async_stream(
        fn {name, fun} -> {name, fun.()} end,
        timeout: timeout_ms,
        on_timeout: :kill_task,
        max_concurrency: max(length(providers), 1)
      )
      |> Enum.flat_map(fn
        {:ok, quote} -> [quote]
        {:exit, _} -> []
      end)

    case quotes do
      [] -> {:error, :no_quotes}
      list -> {:ok, Enum.min_by(list, fn {_name, price} -> price end)}
    end
  end
end
