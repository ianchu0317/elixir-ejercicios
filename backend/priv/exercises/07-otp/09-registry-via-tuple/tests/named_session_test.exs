defmodule NamedSessionTest do
  use ExUnit.Case

  setup do
    reg = :"reg_#{System.unique_integer([:positive])}"
    {:ok, _} = Registry.start_link(keys: :unique, name: reg)
    {:ok, reg: reg}
  end

  test "registra por string, evita duplicados y se limpia solo al morir", %{reg: reg} do
    assert NamedSession.lookup(reg, "sess-abc") == :error

    assert {:ok, pid} = NamedSession.start_link(reg, "sess-abc", %{cart: 1})
    assert NamedSession.lookup(reg, "sess-abc") == {:ok, pid}
    assert {:error, {:already_started, ^pid}} = NamedSession.start_link(reg, "sess-abc")

    assert NamedSession.put_value(reg, "sess-abc", :user, "ana") == :ok
    assert NamedSession.get_value(reg, "sess-abc", :user) == "ana"

    GenServer.stop(pid)
    Process.sleep(20)
    assert NamedSession.lookup(reg, "sess-abc") == :error
  end
end
