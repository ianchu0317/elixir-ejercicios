defmodule PipelineDebugTest do
  use ExUnit.Case

  test "predice la salida etiquetada de IO.inspect" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      PipelineDebug.run()
    end)
  end
end
