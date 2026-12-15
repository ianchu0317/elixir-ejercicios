defmodule TicketPricing do
  def price(age) when age < 18, do: 1500
  def price(age) when age < 6, do: 0
  def price(age) when age >= 65, do: 1000
  def price(age) when is_integer(age), do: 3000
  def price(_other), do: {:error, :invalid_age}
end
