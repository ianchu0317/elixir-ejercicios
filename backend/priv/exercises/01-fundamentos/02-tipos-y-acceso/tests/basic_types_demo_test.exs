defmodule BasicTypesDemoTest do
  use ExUnit.Case

  test "predice la salida de tuplas, listas y maps" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      BasicTypesDemo.run()
    end)
  end
end
