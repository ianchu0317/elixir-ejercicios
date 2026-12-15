defmodule OtpCodeStoreTest do
  use ExUnit.Case

  test "valida código una sola vez y expira pasado el TTL" do
    {:ok, srv} = OtpCodeStore.start_link()

    assert OtpCodeStore.put(srv, "ana", "1111", 500) == :ok
    assert OtpCodeStore.verify(srv, "ana", "9999") == {:error, :invalid}
    assert OtpCodeStore.verify(srv, "ana", "1111") == :ok
    assert OtpCodeStore.verify(srv, "ana", "1111") == {:error, :invalid}

    assert OtpCodeStore.put(srv, "luis", "2222", 45) == :ok
    Process.sleep(80)
    assert OtpCodeStore.verify(srv, "luis", "2222") == {:error, :invalid}
  end

  test "un timer viejo no borra un código renovado más reciente" do
    {:ok, srv} = OtpCodeStore.start_link()

    assert OtpCodeStore.put(srv, "ana", "OLD", 50) == :ok
    Process.sleep(20)
    assert OtpCodeStore.put(srv, "ana", "NEW", 400) == :ok

    Process.sleep(60)
    assert OtpCodeStore.verify(srv, "ana", "NEW") == :ok
  end
end
