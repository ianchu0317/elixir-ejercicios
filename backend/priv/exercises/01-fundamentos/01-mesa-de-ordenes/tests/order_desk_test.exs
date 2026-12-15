defmodule OrderDeskTest do
  use ExUnit.Case

  describe "describe_result/1" do
    test "orden aprobada con total positivo" do
      assert OrderDesk.describe_result({:ok, 1500}) == "Orden aprobada por $1500"
    end

    test "orden con total cero es gratuita" do
      assert OrderDesk.describe_result({:ok, 0}) == "Orden gratuita"
    end

    test "error por falta de stock" do
      assert OrderDesk.describe_result({:error, :no_stock}) == "Sin stock"
    end

    test "cualquier otro error muestra el motivo" do
      assert OrderDesk.describe_result({:error, :card_declined}) == "Error: card_declined"
      assert OrderDesk.describe_result({:error, :timeout}) == "Error: timeout"
    end
  end

  describe "shipping_cost/1" do
    test "paquete liviano a Argentina" do
      assert OrderDesk.shipping_cost(%{country: "AR", weight: 0.5}) == 500
      assert OrderDesk.shipping_cost(%{country: "AR", weight: 1}) == 500
    end

    test "paquete mediano a Argentina" do
      assert OrderDesk.shipping_cost(%{country: "AR", weight: 3}) == 1200
      assert OrderDesk.shipping_cost(%{country: "AR", weight: 5}) == 1200
    end

    test "paquete pesado a Argentina" do
      assert OrderDesk.shipping_cost(%{country: "AR", weight: 12}) == 3000
    end

    test "acepta maps con claves extra" do
      assert OrderDesk.shipping_cost(%{country: "AR", weight: 2, gift: true, id: 7}) == 1200
    end

    test "otros países no tienen envío" do
      assert OrderDesk.shipping_cost(%{country: "UY", weight: 1}) == :not_available
      assert OrderDesk.shipping_cost(%{country: "CL", weight: 30}) == :not_available
    end
  end

  describe "first_two_items/1" do
    test "dos o más ítems devuelve los dos primeros" do
      assert OrderDesk.first_two_items(%{items: [:mouse, :keyboard, :monitor]}) == {:mouse, :keyboard}
      assert OrderDesk.first_two_items(%{items: ["a", "b"]}) == {"a", "b"}
    end

    test "un solo ítem devuelve el ítem y nil" do
      assert OrderDesk.first_two_items(%{items: [:mouse]}) == {:mouse, nil}
    end

    test "lista vacía devuelve :empty" do
      assert OrderDesk.first_two_items(%{items: []}) == :empty
    end
  end
end
