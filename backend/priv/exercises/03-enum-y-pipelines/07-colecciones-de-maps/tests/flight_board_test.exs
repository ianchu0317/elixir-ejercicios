defmodule FlightBoardTest do
  use ExUnit.Case

  @flights [
    %{code: "AR1", origin: "AEP", dest: "BRC", price: 120_000},
    %{code: "FO2", origin: "AEP", dest: "BRC", price: 85_000},
    %{code: "AR9", origin: "COR", dest: "MDZ", price: 60_000}
  ]

  test "codes_by_dest agrupa por destino y ordena códigos por precio ascendente" do
    assert FlightBoard.codes_by_dest(@flights) == %{
             "BRC" => ["FO2", "AR1"],
             "MDZ" => ["AR9"]
           }
  end

  test "cheapest_from devuelve el vuelo más barato o nil si no hay" do
    assert FlightBoard.cheapest_from(@flights, "AEP").code == "FO2"
    assert FlightBoard.cheapest_from(@flights, "USH") == nil
  end
end
