defmodule Dojo.SandboxSafetyTest do
  use ExUnit.Case

  alias Dojo.Runner.{Result, Sandbox}

  test "loop infinito es cortado por timeout sin tumbar la plataforma" do
    job = %{
      files: %{
        "lib/loop.ex" => "defmodule Loop do def spin, do: spin() end",
        "test/loop_test.exs" => """
        defmodule LoopTest do
          use ExUnit.Case
          test "se cuelga" do
            Loop.spin()
          end
        end
        """
      },
      compile: ["lib/loop.ex"],
      tests: ["test/loop_test.exs"],
      timeout_ms: 1_500,
      memory_mb: 128
    }

    raw = Sandbox.run(job)
    res = Result.build(raw)

    assert res.status == "timeout"
    assert res.headline =~ "tardó demasiado"
  end

  test "loop infinito en tiempo de compilación es matado por el timeout del SO" do
    job = %{
      files: %{
        "lib/compile_hang.ex" => """
        defmodule CompileHang do
          Enum.each(Stream.cycle([1]), fn _ -> Process.sleep(50) end)
        end
        """,
        "test/t_test.exs" => "defmodule TTest do use ExUnit.Case; test \"ok\", do: assert(true) end"
      },
      compile: ["lib/compile_hang.ex"],
      tests: ["test/t_test.exs"],
      timeout_ms: 500,
      memory_mb: 128
    }

    raw = Sandbox.run(job)
    res = Result.build(raw)

    assert raw.timed_out
    assert res.status == "timeout"
  end

  test "consumo excesivo de memoria es detenido sin tumbar la plataforma" do
    job = %{
      files: %{
        "lib/hog.ex" => """
        defmodule Hog do
          def eat(acc \\\\ []) do
            eat([:binary.copy(<<0>>, 1_000_000) | acc])
          end
        end
        """,
        "test/hog_test.exs" => """
        defmodule HogTest do
          use ExUnit.Case
          test "consume memoria" do
            Hog.eat()
          end
        end
        """
      },
      compile: ["lib/hog.ex"],
      tests: ["test/hog_test.exs"],
      timeout_ms: 8_000,
      memory_mb: 48
    }

    raw = Sandbox.run(job)
    res = Result.build(raw)

    assert res.status in ["memory", "failed", "crashed"]
  end

  test "System.halt/1 en código del alumno no afecta a la plataforma" do
    job = %{
      files: %{
        "lib/evil.ex" => "defmodule Evil do def quit, do: System.halt(99) end",
        "test/evil_test.exs" => """
        defmodule EvilTest do
          use ExUnit.Case
          test "hace halt" do
            Evil.quit()
          end
        end
        """
      },
      compile: ["lib/evil.ex"],
      tests: ["test/evil_test.exs"],
      timeout_ms: 5_000,
      memory_mb: 128
    }

    raw = Sandbox.run(job)
    res = Result.build(raw)

    assert res.status == "crashed"
  end

  test "error de compilación informa archivo, línea y explicación en español" do
    job = %{
      files: %{
        "lib/bad.ex" => """
        defmodule Bad do
          def sum(a, b) do
            a + no_existe
          end
        end
        """,
        "test/bad_test.exs" => """
        defmodule BadTest do
          use ExUnit.Case
          test "ok", do: assert(true)
        end
        """
      },
      compile: ["lib/bad.ex"],
      tests: ["test/bad_test.exs"],
      timeout_ms: 5_000,
      memory_mb: 128
    }

    res = Sandbox.run(job) |> Result.build()
    assert res.status == "compile_error"
    assert [err | _] = res.compile_errors
    assert err["file"] == "lib/bad.ex"
    assert err["line"] == 3
    assert err["explanation"] =~ "no_existe"
  end
end
