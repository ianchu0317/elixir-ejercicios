defmodule TicketPricing do
  def price(age) when not is_integer(age) or age < 0, do: {:error, :invalid_age}
  def price(age) when age < 6, do: 0
  def price(age) when age < 18, do: 1500
  def price(age) when age >= 65, do: 1000
  def price(_age), do: 3000
end
