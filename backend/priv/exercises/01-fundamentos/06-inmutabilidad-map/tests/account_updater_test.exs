defmodule AccountUpdaterTest do
  use ExUnit.Case

  test "actualiza balance, months y audited conservando las demás claves" do
    initial = %{owner: "Caro", balance: 1000, months: 4}
    updated = AccountUpdater.close_month(initial, 150)

    assert updated == %{owner: "Caro", balance: 1150, months: 5, audited: true}
    assert initial.balance == 1000
  end
end
