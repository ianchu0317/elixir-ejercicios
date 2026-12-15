defmodule Coupon do
  @enforce_keys [:code, :percent]
  defstruct [:code, :percent, used: false]

  def new(code, percent)
      when is_binary(code) and code != "" and is_integer(percent) and percent >= 1 and percent <= 50 do
    {:ok, %__MODULE__{code: code, percent: percent}}
  end

  def new(_code, _percent), do: {:error, :invalid_coupon}

  def redeem(%__MODULE__{used: false} = coupon), do: {:ok, %{coupon | used: true}}
  def redeem(%__MODULE__{used: true}), do: {:error, :already_used}
end
