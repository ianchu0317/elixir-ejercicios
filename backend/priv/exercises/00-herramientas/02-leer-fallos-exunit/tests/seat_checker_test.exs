defmodule SeatCheckerTest do
  use ExUnit.Case

  setup do
    hall = %{taken: ["A1", "A2"], vip_seats: ["V1"]}
    {:ok, hall: hall}
  end

  describe "can_book?/2" do
    test "acepta butacas libres y rechaza ocupadas o VIP", %{hall: hall} do
      assert SeatChecker.can_book?(hall, "B4")
      refute SeatChecker.can_book?(hall, "A1")
      refute SeatChecker.can_book?(hall, "V1")
    end
  end

  describe "reserve/2" do
    test "devuelve {:ok, hall_actualizado} o {:error, :unavailable}", %{hall: hall} do
      assert {:ok, updated} = SeatChecker.reserve(hall, "B4")
      refute SeatChecker.can_book?(updated, "B4")
      assert SeatChecker.reserve(hall, "A2") == {:error, :unavailable}
      assert SeatChecker.reserve(hall, "V1") == {:error, :unavailable}
    end
  end
end
