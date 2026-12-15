defmodule Mix.Tasks.Exercises.New do
  @shortdoc "Genera el esqueleto mínimo de un ejercicio nuevo"
  @moduledoc """
  Crea la carpeta y los archivos base de un ejercicio:

      mix exercises.new 01-fundamentos 02-tuplas --type predict
      mix exercises.new 02-recursion 05-suma --type implement

  Tipos soportados: `predict`, `complete`, `implement`, `find_bug`.
  """
  use Mix.Task

  @allowed_types ~w(predict complete implement find_bug)

  @impl true
  def run(args) do
    {opts, positional, _} = OptionParser.parse(args, strict: [type: :string, title: :string])
    type = opts[:type] || "implement"

    unless type in @allowed_types do
      Mix.raise("--type inválido (#{inspect(type)}). Usá uno de: #{Enum.join(@allowed_types, ", ")}")
    end

    {module_id, slug} =
      case positional do
        [m, s] -> {m, s}
        _ -> Mix.raise("Uso: mix exercises.new <modulo> <slug> --type predict|complete|implement|find_bug")
      end

    root = Path.expand("priv/exercises", File.cwd!())
    ex_dir = Path.join([root, module_id, slug])

    if File.exists?(ex_dir) do
      Mix.raise("El directorio ya existe: #{ex_dir}")
    end

    snake = slug |> String.replace(~r/^\d+-/, "") |> String.replace("-", "_")
    camel = Macro.camelize(snake)
    title = opts[:title] || humanize(slug)

    files =
      case type do
        "predict" -> predict_files(title, snake, camel)
        _ -> code_files(type, title, snake, camel)
      end

    for {rel, content} <- files do
      target = Path.join(ex_dir, rel)
      File.mkdir_p!(Path.dirname(target))
      File.write!(target, content)
    end

    Mix.shell().info("✔ Creado #{module_id}/#{slug} (#{type}) en #{ex_dir}")
  end

  defp predict_files(title, snake, camel) do
    code = """
    defmodule #{camel} do
      def run do
        IO.inspect(:todo)
      end
    end
    """

    %{
      "exercise.md" => """
      ---
      title: "#{title}"
      type: predict
      main_file: prediccion.txt
      readonly:
        - lib/#{snake}.ex
      ---
      ## Enunciado

      Leé `lib/#{snake}.ex` y escribí en `prediccion.txt` exactamente las líneas que imprime `#{camel}.run/0`.

      ## Pista 1

      Seguí cada línea en orden y recordá qué devuelve `IO.inspect/1`.

      ## Pista 2

      Escribí una salida por línea con el mismo formato que muestra Elixir al inspeccionar el valor.
      """,
      "starter/prediccion.txt" => "\n",
      "starter/lib/#{snake}.ex" => code,
      "solution/prediccion.txt" => ":todo\n",
      "solution/lib/#{snake}.ex" => code,
      "tests/#{snake}_test.exs" => """
      defmodule #{camel}Test do
        use ExUnit.Case

        test "la predicción coincide con la salida real" do
          DojoTest.Predict.assert_prediction("prediccion.txt", fn ->
            #{camel}.run()
          end)
        end
      end
      """
    }
  end

  defp code_files(type, title, snake, camel) do
    starter_body =
      case type do
        "find_bug" -> ":wrong"
        _ -> ":todo"
      end

    %{
      "exercise.md" => """
      ---
      title: "#{title}"
      type: #{type}
      main_file: lib/#{snake}.ex
      ---
      ## Enunciado

      Completá `#{camel}.solve/1`.

      ## Pista 1

      Orientación conceptual sobre la idea principal del ejercicio.

      ## Pista 2

      Pista concreta sobre la sintaxis o función necesaria.
      """,
      "starter/lib/#{snake}.ex" => """
      defmodule #{camel} do
        def solve(_input) do
          #{starter_body}
        end
      end
      """,
      "solution/lib/#{snake}.ex" => """
      defmodule #{camel} do
        def solve(input) do
          input
        end
      end
      """,
      "tests/#{snake}_test.exs" => """
      defmodule #{camel}Test do
        use ExUnit.Case

        test "caso básico" do
          assert #{camel}.solve(:ok) == :ok
        end
      end
      """
    }
  end

  defp humanize(slug) do
    slug
    |> String.replace(~r/^\d+-/, "")
    |> String.replace("-", " ")
    |> String.capitalize()
  end
end
