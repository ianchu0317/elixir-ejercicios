defmodule AnonDemoTest do
  use ExUnit.Case

  test "predice funciones anónimas y captura &" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      AnonDemo.run()
    end)
  end
end
