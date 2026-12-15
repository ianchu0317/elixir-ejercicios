defmodule RecursionTraceTest do
  use ExUnit.Case

  test "predice el orden al desapilar y el valor acumulado" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      RecursionTrace.run()
    end)
  end
end
