defmodule Coupon do
  # Declarar @enforce_keys [:code, :percent] antes del defstruct
  defstruct [:code, :percent, used: false]

  def new(code, percent) do
    _ = {code, percent}
    :todo
  end

  def redeem(%__MODULE__{} = coupon) do
    _ = coupon
    :todo
  end
end
