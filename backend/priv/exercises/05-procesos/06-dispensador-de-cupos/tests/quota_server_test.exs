defmodule QuotaServerTest do
  use ExUnit.Case

  alias DojoTest.Concurrency

  describe "operaciones secuenciales" do
    test "inicia con el cupo indicado y permite consultarlo" do
      pid = QuotaServer.start(5)
      assert is_pid(pid)
      assert pid != self()
      assert QuotaServer.available(pid) == 5
    end

    test "claim descuenta cuando alcanza y rechaza todo cuando no alcanza" do
      pid = QuotaServer.start(4)
      assert QuotaServer.claim(pid) == {:ok, 3}
      assert QuotaServer.claim(pid, 2) == {:ok, 1}
      assert QuotaServer.claim(pid, 2) == {:error, :sold_out}
      assert QuotaServer.available(pid) == 1
      assert QuotaServer.claim(pid, 1) == {:ok, 0}
      assert QuotaServer.claim(pid) == {:error, :sold_out}
    end

    test "release devuelve cupos y vuelven a poder tomarse" do
      pid = QuotaServer.start(1)
      assert QuotaServer.claim(pid) == {:ok, 0}
      assert QuotaServer.release(pid, 3) == :ok
      assert QuotaServer.available(pid) == 3
      assert QuotaServer.claim(pid, 3) == {:ok, 0}
    end

    test "ignora mensajes desconocidos y no confunde mensajes en el buzón del cliente" do
      pid = QuotaServer.start(2)
      send(pid, :mensaje_basura)
      send(pid, {:otro, 123})
      send(self(), {:mensaje_viejo_en_mi_buzon, 999})

      assert QuotaServer.claim(pid) == {:ok, 1}
      assert_received {:mensaje_viejo_en_mi_buzon, 999}
    end
  end

  describe "concurrencia" do
    test "80 procesos disputan 10 cupos: exactamente 10 ganan y 70 reciben :sold_out" do
      Concurrency.repeat(15, fn _round ->
        pid = QuotaServer.start(10)

        results = Concurrency.race(80, fn _i -> QuotaServer.claim(pid) end)

        oks = for {:ok, rem} <- results, do: rem
        errors = Enum.filter(results, &(&1 == {:error, :sold_out}))

        assert length(oks) == 10
        assert Enum.sort(oks) == Enum.to_list(0..9)
        assert length(errors) == 70
        assert QuotaServer.available(pid) == 0
      end)
    end

    test "la última unidad disputada por 40 procesos la gana uno solo" do
      Concurrency.repeat(20, fn _round ->
        pid = QuotaServer.start(1)
        results = Concurrency.race(40, fn _i -> QuotaServer.claim(pid) end)

        assert Enum.frequencies(results) == %{{:ok, 0} => 1, {:error, :sold_out} => 39}
        assert QuotaServer.available(pid) == 0
      end)
    end

    test "claims y releases concurrentes conservan el invariante de stock" do
      pid = QuotaServer.start(20)

      results =
        Concurrency.race(60, fn i ->
          if rem(i, 3) == 0 do
            QuotaServer.release(pid, 1)
            :released
          else
            QuotaServer.claim(pid, 2)
          end
        end)

      released = Enum.count(results, &(&1 == :released))
      claimed = Enum.count(results, &match?({:ok, _}, &1)) * 2

      assert QuotaServer.available(pid) == 20 + released - claimed
    end
  end
end
