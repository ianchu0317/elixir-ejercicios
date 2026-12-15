defmodule SeatChecker do
  def can_book?(hall, seat) do
    seat not in hall.taken and seat not in hall.vip_seats
  end

  def reserve(hall, seat) do
    if can_book?(hall, seat) do
      {:ok, %{hall | taken: [seat | hall.taken]}}
    else
      {:error, :unavailable}
    end
  end
end
