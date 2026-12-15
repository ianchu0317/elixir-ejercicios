defmodule RegisteredEchoTest do
  use ExUnit.Case

  setup do
    name = :"echo_#{System.unique_integer([:positive])}"
    on_exit(fn -> RegisteredEcho.stop(name) end)
    {:ok, name: name}
  end

  test "devuelve :not_running si no arrancó, registra por nombre y rechaza duplicados", %{name: name} do
    assert RegisteredEcho.echo(name, "hola") == {:error, :not_running}

    assert {:ok, pid} = RegisteredEcho.start(name)
    assert Process.whereis(name) == pid
    assert RegisteredEcho.start(name) == {:error, :already_started}

    assert RegisteredEcho.echo(name, "hola OTP") == {:ok, "hola OTP"}

    assert RegisteredEcho.stop(name) == :ok
    assert Process.whereis(name) == nil
  end
end
