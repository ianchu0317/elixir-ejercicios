defmodule CouponTest do
  use ExUnit.Case

  test "@enforce_keys impide construir Coupon sin :code o :percent" do
    assert_raise ArgumentError, fn ->
      Code.eval_string("%Coupon{code: \"OFF10\"}")
    end
  end

  test "new/2 valida rango y tipo" do
    assert {:ok, %Coupon{code: "FIUBA20", percent: 20, used: false}} = Coupon.new("FIUBA20", 20)
    assert Coupon.new("", 20) == {:error, :invalid_coupon}
    assert Coupon.new("BIG", 80) == {:error, :invalid_coupon}
    assert Coupon.new("ZERO", 0) == {:error, :invalid_coupon}
  end

  test "redeem/1 marca el cupón como usado una sola vez" do
    {:ok, c} = Coupon.new("FIUBA10", 10)
    assert {:ok, used} = Coupon.redeem(c)
    assert used.used == true
    assert Coupon.redeem(used) == {:error, :already_used}
  end
end
