defmodule StrategyDemoTest do
  use ExUnit.Case

  @tag :capture_log
  test "predice el impacto de :rest_for_one y :one_for_all" do
    DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
      StrategyDemo.run()
    end)
  end
end
