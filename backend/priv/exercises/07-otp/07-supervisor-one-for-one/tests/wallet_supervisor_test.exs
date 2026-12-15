defmodule WalletSupervisorTest do
  use ExUnit.Case

  @tag :capture_log
  test "si cae A se reinicia con nuevo PID y estado inicial, mientras B conserva PID y saldo" do
    a = :"wallet_a_#{System.unique_integer([:positive])}"
    b = :"wallet_b_#{System.unique_integer([:positive])}"

    start_supervised!({WalletSupervisor, {a, b}})

    pid_a1 = Process.whereis(a)
    pid_b1 = Process.whereis(b)
    assert is_pid(pid_a1) and is_pid(pid_b1)

    assert WalletWorker.deposit(a, 50) == 150
    assert WalletWorker.deposit(b, 90) == 190

    ref_a = Process.monitor(pid_a1)
    WalletWorker.crash(a)
    assert_receive {:DOWN, ^ref_a, :process, ^pid_a1, _}, 300

    Process.sleep(30)
    pid_a2 = Process.whereis(a)

    assert is_pid(pid_a2) and pid_a2 != pid_a1
    assert WalletWorker.balance(a) == 100

    assert Process.whereis(b) == pid_b1
    assert WalletWorker.balance(b) == 190
  end
end
