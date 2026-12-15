defmodule DurableLedgerTest do
  use ExUnit.Case

  @tag :capture_log
  test "recupera todas las ventas desde disco cuando el proceso crashea y el Supervisor lo reinicia" do
    id = System.unique_integer([:positive])
    name = :"ledger_#{id}"
    path = Path.join(System.tmp_dir!(), "ledger_#{id}.bin")
    on_exit(fn -> File.rm(path); File.rm(path <> ".tmp") end)

    children = [{DurableLedger, [name: name, path: path, default: %{}]}]
    {:ok, sup} = Supervisor.start_link(children, strategy: :one_for_one)
    on_exit(fn -> if Process.alive?(sup), do: Supervisor.stop(sup) end)

    pid1 = Process.whereis(name)
    assert DurableLedger.record_sale(name, "ord-1", 4500) == :ok
    assert DurableLedger.record_sale(name, "ord-2", 9000) == :ok

    ref = Process.monitor(pid1)
    Process.exit(pid1, :kill)
    assert_receive {:DOWN, ^ref, :process, ^pid1, :killed}, 300
    Process.sleep(40)

    pid2 = Process.whereis(name)
    assert is_pid(pid2) and pid2 != pid1
    assert DurableLedger.all_sales(name) == %{"ord-1" => 4500, "ord-2" => 9000}
  end
end
