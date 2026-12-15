defmodule AccountUpdater do
  def close_month(account, interest) do
    Map.put(account, :balance, account.balance + interest)
    Map.put(account, :months, account.months + 1)
    Map.put(account, :audited, true)
    account
  end
end
