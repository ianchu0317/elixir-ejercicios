defmodule SeatChecker do
  def can_book?(hall, seat) do
    seat not in hall.taken
  end

  def reserve(hall, seat) do
    if can_book?(hall, seat) do
      {:ok, %{hall | taken: [seat | hall.taken]}}
    else
      {:error, :taken}
    end
  end
end
