defmodule BatchReservation do
  def hold(categories, request) when is_map(categories) and is_map(request) and map_size(request) > 0 do
    _ = {categories, request}
    :todo
  end
end
