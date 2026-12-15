defmodule SequenceAgentTest do
  use ExUnit.Case

  test "entrega números únicos y consecutivos incluso bajo 60 llamadas concurrentes" do
    {:ok, ag} = SequenceAgent.start_link(100)
    assert SequenceAgent.current(ag) == 100
    assert SequenceAgent.next(ag) == 100
    assert SequenceAgent.skip(ag, 9) == :ok
    assert SequenceAgent.current(ag) == 110

    nums = DojoTest.Concurrency.race(60, fn _ -> SequenceAgent.next(ag) end)
    assert Enum.sort(nums) == Enum.to_list(110..169)
  end
end
