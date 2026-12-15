defmodule NotifierTest do
  use ExUnit.Case

  test "envía {:alert, id, valor} cuando alcanza el umbral" do
    assert Notifier.notify_if_high(self(), :cpu, 92) == :sent
    assert_receive {:alert, :cpu, 92}, 100
  end

  test "no ensucia el buzón debajo del umbral" do
    assert Notifier.notify_if_high(self(), :cpu, 45) == :ignored
    refute_receive {:alert, _, _}, 50
  end
end
