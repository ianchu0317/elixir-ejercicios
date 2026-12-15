defmodule StaleSnapshotDemoTest do
  use ExUnit.Case

  test "evidencia la sobreventa cuando dos llamadas leen la misma copia inmutable" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      StaleSnapshotDemo.run()
    end)
  end
end
