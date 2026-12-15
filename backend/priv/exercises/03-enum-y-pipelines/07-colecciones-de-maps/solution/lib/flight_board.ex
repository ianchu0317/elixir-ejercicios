defmodule FlightBoard do
  def codes_by_dest(flights) do
    flights
    |> Enum.group_by(& &1.dest)
    |> Map.new(fn {dest, group} ->
      codes = group |> Enum.sort_by(& &1.price) |> Enum.map(& &1.code)
      {dest, codes}
    end)
  end

  def cheapest_from(flights, origin) do
    flights
    |> Enum.filter(&(&1.origin == origin))
    |> Enum.min_by(& &1.price, fn -> nil end)
  end
end
