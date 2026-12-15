defmodule GenServerFlowDemoTest do
  use ExUnit.Case

  test "predice contexto de ejecución y orden FIFO cast->call" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      GenServerFlowDemo.run()
    end)
  end
end
