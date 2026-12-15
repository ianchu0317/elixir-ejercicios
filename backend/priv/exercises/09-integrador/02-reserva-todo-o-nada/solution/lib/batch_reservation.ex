defmodule BatchReservation do
  def hold(categories, request) when is_map(categories) and is_map(request) and map_size(request) > 0 do
    cond do
      not Enum.all?(request, fn {cat, _qty} -> Map.has_key?(categories, cat) end) ->
        {:error, :unknown_category}

      not Enum.all?(request, fn {cat, qty} -> qty > 0 and categories[cat].available >= qty end) ->
        {:error, :insufficient}

      true ->
        updated =
          Enum.reduce(request, categories, fn {cat, qty}, acc ->
            Map.update!(acc, cat, fn s ->
              %{s | available: s.available - qty, reserved: s.reserved + qty}
            end)
          end)

        {:ok, updated}
    end
  end
end
