defmodule AccountUpdater do
  def close_month(account, interest) do
    account
    |> Map.put(:balance, account.balance + interest)
    |> Map.put(:months, account.months + 1)
    |> Map.put(:audited, true)
  end
end
