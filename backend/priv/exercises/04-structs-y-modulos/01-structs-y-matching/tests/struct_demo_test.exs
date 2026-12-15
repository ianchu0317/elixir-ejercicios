defmodule StructDemoTest do
  use ExUnit.Case

  test "predice defaults y matching sobre structs" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      StructDemo.run()
    end)
  end
end
