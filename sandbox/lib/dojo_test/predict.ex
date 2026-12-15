defmodule DojoTest.Predict do
  @moduledoc """
  Helper para ejercicios "predecí el resultado".

  Ejecuta `fun`, captura lo que imprime y lo compara (normalizando espacios
  al final de cada línea) con lo que el alumno escribió en el archivo de
  predicción.
  """
  import ExUnit.Assertions

  def assert_prediction(file \\ "prediccion.txt", fun) do
    predicted = file |> File.read() |> case do
      {:ok, text} -> text
      _ -> ""
    end

    if normalize(predicted) == "" do
      flunk("Todavía no escribiste tu predicción en #{file}. Escribila antes de ejecutar: la idea es pensar primero.")
    end

    actual = ExUnit.CaptureIO.capture_io(fun)
    IO.write(actual)

    if normalize(actual) != normalize(predicted) do
      flunk("""
      Tu predicción no coincide con la salida real.

      Tu predicción:
      #{indent(predicted)}

      Salida real:
      #{indent(actual)}
      """)
    end

    :ok
  end

  def normalize(text) do
    text
    |> String.replace("\r\n", "\n")
    |> String.split("\n")
    |> Enum.map(&String.trim_trailing/1)
    |> Enum.join("\n")
    |> String.trim()
  end

  defp indent(text), do: text |> normalize() |> String.split("\n") |> Enum.map_join("\n", &("    " <> &1))
end
