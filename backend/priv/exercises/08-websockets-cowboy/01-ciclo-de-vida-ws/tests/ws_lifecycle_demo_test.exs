defmodule WsLifecycleDemoTest do
  use ExUnit.Case

  test "predice el ciclo de vida y el aislamiento por conexión" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      WsLifecycleDemo.run()
    end)
  end
end
