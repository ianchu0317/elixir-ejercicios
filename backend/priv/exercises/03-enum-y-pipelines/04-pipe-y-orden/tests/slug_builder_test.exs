defmodule SlugBuilderTest do
  use ExUnit.Case

  test "normaliza espacios, mayúsculas, vacíos y duplicados" do
    assert SlugBuilder.normalize_tags("  Elixir, OTP , , beam, elixir  ") == "elixir/otp/beam"
    assert SlugBuilder.normalize_tags("   ,  ") == ""
    assert SlugBuilder.normalize_tags("Cowboy") == "cowboy"
  end
end
