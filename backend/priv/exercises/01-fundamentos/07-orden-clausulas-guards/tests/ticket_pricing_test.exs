defmodule TicketPricingTest do
  use ExUnit.Case

  test "aplica la tarifa correcta en cada tramo de edad" do
    assert TicketPricing.price(0) == 0
    assert TicketPricing.price(4) == 0
    assert TicketPricing.price(12) == 1500
    assert TicketPricing.price(30) == 3000
    assert TicketPricing.price(70) == 1000
  end

  test "rechaza edades negativas o tipos no enteros" do
    assert TicketPricing.price(-3) == {:error, :invalid_age}
    assert TicketPricing.price("20") == {:error, :invalid_age}
    assert TicketPricing.price(10.5) == {:error, :invalid_age}
    assert TicketPricing.price(nil) == {:error, :invalid_age}
  end
end
