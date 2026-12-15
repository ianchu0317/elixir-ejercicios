defmodule Dojo.Runner.Explain do
  @moduledoc """
  Traduce errores de Elixir/ExUnit a explicaciones en castellano pensadas para
  alguien que recién empieza. Siempre se conserva el mensaje original.
  """

  # --- titular general -------------------------------------------------------

  def headline("passed", c, _), do: "¡Todos los tests pasaron! (#{c.passed}/#{c.total})"
  def headline("failed", %{total: 0}, _), do: "No se ejecutó ningún test."
  def headline("failed", c, _), do: "Fallaron #{c.failed} de #{c.total} tests."
  def headline("compile_error", _, _), do: "El código no compila. Revisá los errores de abajo (archivo y línea)."

  def headline("timeout", _, raw),
    do:
      "Tu código tardó demasiado (#{Float.round(raw.elapsed_ms / 1000, 1)} s) y se cortó la ejecución. " <>
        "¿Un loop infinito, una recursión sin caso base o un receive que espera un mensaje que nunca llega?"

  def headline("memory", _, _),
    do: "La ejecución superó el límite de memoria y fue detenida. ¿Una recursión o una lista que crece sin parar?"

  def headline("crashed", _, _),
    do: "La VM de prueba terminó de forma inesperada (¿System.halt/1 o un error fatal?). Mirá la salida cruda."

  def headline(_, _, _), do: ""

  # --- errores de compilación ------------------------------------------------

  def diagnostic(d) do
    msg = d["message"] || ""

    Map.merge(d, %{
      "explanation" => explain_compile(msg),
      "where" => location_text(d["file"], d["line"])
    })
  end

  defp location_text(nil, _), do: nil
  defp location_text(file, nil), do: file
  defp location_text(file, line), do: "#{file}:#{line}"

  @compile_rules [
    {~r/undefined variable "(\w+)"/,
     "La variable `\\1` no existe en ese punto. ¿Está bien escrita? ¿La definiste antes de usarla, dentro de la misma función?"},
    {~r/variable "(\w+)" is unused/,
     "La variable `\\1` se define pero nunca se usa. Si es a propósito, nombrala `_\\1`. (Es solo una advertencia.)"},
    {~r/undefined function (\S+)/,
     "La función `\\1` no existe en este módulo. ¿Está bien escrito el nombre? ¿Coincide la cantidad de argumentos (aridad)?"},
    {~r/cannot invoke remote function .* inside (a )?match/,
     "No se puede llamar a una función del lado izquierdo de `=` ni en un patrón: ahí solo van patrones (variables, literales, tuplas, listas, maps)."},
    {~r/missing terminator: (\S+)/,
     "Falta cerrar algo: se esperaba `\\1`. Revisá que cada `do` tenga su `end` y que paréntesis, corchetes y llaves estén balanceados."},
    {~r/unexpected reserved word: end/,
     "Hay un `end` de más (o falta un `do`). Revisá la estructura de bloques."},
    {~r/syntax error/,
     "Error de sintaxis: el código no tiene una forma válida de Elixir. Mirá la línea indicada y la anterior."},
    {~r/unexpected token/,
     "Hay un símbolo que no se esperaba en ese lugar. Revisá comas, paréntesis y operadores cerca de la línea indicada."},
    {~r/module (\S+) is not loaded and could not be found/,
     "El módulo `\\1` no existe. ¿Está bien escrito? ¿Lo definiste con `defmodule`?"},
    {~r/(\S+)\.__struct__\/\d+ is undefined/,
     "Se usa el struct `%\\1{}` pero ese módulo no define `defstruct`."},
    {~r/unknown key :(\w+) for struct/,
     "El struct no tiene el campo `:\\1`. Revisá los campos declarados en `defstruct`."},
    {~r/def (\S+) defines defaults multiple times/,
     "Valores por defecto (`\\\\\\\\`) declarados en más de una cláusula de `\\1`. Declaralos una vez en una cabecera sin cuerpo."},
    {~r/this clause .* cannot match because a previous clause/,
     "Esta cláusula nunca se va a ejecutar porque una anterior ya acepta los mismos argumentos. El orden de las cláusulas importa."},
    {~r/cannot use \^(\w+) outside of match clauses/,
     "El operador pin `^\\1` solo tiene sentido dentro de un patrón (lado izquierdo de `=`, `case`, cabeza de función)."},
    {~r/invalid expression in guard/,
     "En un guard (`when`) solo se permiten algunas funciones (comparaciones, `is_integer/1`, `rem/2`, etc.), no funciones propias."}
  ]

  defp explain_compile(msg) do
    Enum.find_value(@compile_rules, "Revisá el código en la línea indicada.", fn {re, text} ->
      if Regex.match?(re, msg), do: Regex.replace(re, Regex.run(re, msg) |> hd(), text)
    end)
  end

  # --- fallas de tests -------------------------------------------------------

  def failure(f) do
    Map.put(f, "explanation", explain_failure(f))
  end

  def unfinished("timeout", _raw),
    do: %{
      "kind" => "timeout",
      "message" => "El test no terminó antes del límite de tiempo.",
      "explanation" =>
        "Este test seguía corriendo cuando se cortó la ejecución. Suele ser un loop infinito, una recursión sin caso base, " <>
          "o un `receive` sin `after` esperando un mensaje que nunca llega."
    }

  def unfinished(_, _raw),
    do: %{
      "kind" => "crashed",
      "message" => "El test no terminó: la VM se cerró mientras corría.",
      "explanation" => "La VM de prueba se cerró en medio de este test (¿`System.halt/1`? ¿límite de memoria?)."
    }

  defp explain_failure(%{"kind" => "assertion"} = f) do
    msg = f["message"] || ""

    cond do
      msg =~ "Todavía no escribiste tu predicción" or msg =~ "Tu predicción no coincide" ->
        nil

      msg =~ "no matching message after" or msg =~ "Assertion failed, no matching message" ->
        "Se esperaba recibir un mensaje y no llegó a tiempo. ¿Tu proceso responde con `send/2` al pid correcto " <>
          "(el que vino en el mensaje) y con la forma exacta que espera el test?"

      msg =~ "Expected truthy" ->
        "Se esperaba un valor verdadero, pero la expresión dio `false` o `nil`."

      msg =~ "Expected false or nil" ->
        "Se esperaba `false` o `nil` (refute), pero la expresión dio un valor verdadero."

      msg =~ "match (=) failed" ->
        "El valor obtenido no encaja con el patrón que espera el test. Compará la forma (tupla, átomos, claves) del valor obtenido con el patrón."

      msg =~ "Expected exception" ->
        "Se esperaba que el código lanzara una excepción, y no la lanzó (o lanzó otra)."

      f["left"] && f["right"] ->
        "El test comparó dos valores y no son iguales. Izquierda: lo que devolvió tu código; derecha: lo esperado."

      true ->
        "La condición que verifica el test no se cumplió."
    end
  end

  defp explain_failure(%{"kind" => "timeout"}),
    do: "El test superó su tiempo máximo. ¿Algún proceso queda esperando un mensaje que nunca llega?"

  defp explain_failure(%{"kind" => "exit", "message" => msg}) do
    cond do
      msg =~ "time out" or msg =~ ":timeout" ->
        "Una llamada (por ejemplo `GenServer.call/2` o `Task.await/2`) no recibió respuesta a tiempo. ¿El servidor responde en todos los casos?"

      msg =~ "no process" or msg =~ ":noproc" ->
        "Se intentó hablar con un proceso que no existe (o ya terminó). ¿Lo iniciaste? ¿El nombre registrado es correcto?"

      msg =~ "killed" ->
        "Un proceso fue terminado (killed). Si fue por memoria, revisá que el estado no crezca sin control."

      true ->
        "Un proceso enlazado terminó y arrastró al test (exit). Mirá el motivo en el mensaje original."
    end
  end

  defp explain_failure(%{"kind" => "error", "exception" => exc, "message" => msg}) do
    explain_exception(exc, msg || "")
  end

  defp explain_failure(%{"kind" => "throw"}), do: "El código hizo `throw` de un valor que nadie atrapó."
  defp explain_failure(_), do: nil

  defp explain_exception("FunctionClauseError", msg) do
    fun = capture(~r/no function clause matching in (\S+)/, msg)

    "Ninguna cláusula de `#{fun}` aceptó esos argumentos. Revisá los patrones y guards de cada cláusula: " <>
      "¿falta una para este caso? Los argumentos recibidos aparecen abajo."
  end

  defp explain_exception("UndefinedFunctionError", msg) do
    fun = capture(~r/function (\S+) is undefined/, msg)

    cond do
      msg =~ "module" and msg =~ "is not available" ->
        "El módulo de `#{fun}` no existe. ¿Está bien escrito el nombre del módulo (`defmodule`)?"

      msg =~ "or private" ->
        "La función `#{fun}` no existe o es privada (`defp`). Revisá nombre, aridad (cantidad de argumentos) y que sea `def`."

      true ->
        "La función `#{fun}` no existe. Revisá nombre y aridad."
    end
  end

  defp explain_exception("MatchError", _),
    do:
      "Un `=` (match) falló: el valor de la derecha no tiene la forma del patrón de la izquierda. " <>
        "Por ejemplo `{:ok, x} = {:error, :motivo}`."

  defp explain_exception("CaseClauseError", _),
    do: "Ninguna rama del `case` coincidió con el valor. ¿Falta una rama (o un `_ ->` final)?"

  defp explain_exception("CondClauseError", _),
    do: "Ninguna condición del `cond` fue verdadera. Suele agregarse una última rama `true ->`."

  defp explain_exception("WithClauseError", _), do: "Ninguna rama del `else` del `with` coincidió."

  defp explain_exception("KeyError", msg) do
    key = capture(~r/key (\S+) not found/, msg)
    "Se pidió la clave `#{key}` y no existe en el map/struct. `map.clave` y `Map.fetch!/2` fallan si la clave no está; `Map.get/3` devuelve un default."
  end

  defp explain_exception("BadMapError", _), do: "Se esperaba un map y llegó otra cosa."
  defp explain_exception("BadStructError", _), do: "Se esperaba un struct de un tipo y llegó otro valor."

  defp explain_exception("ArithmeticError", _),
    do: "Operación aritmética inválida: por ejemplo sumar un número con `nil` o un string, o dividir por cero."

  defp explain_exception("ArgumentError", _),
    do: "Una función recibió un argumento del tipo incorrecto. Mirá el mensaje original para saber cuál."

  defp explain_exception("BadArityError", _),
    do: "Se llamó a una función anónima con una cantidad de argumentos distinta a la que acepta."

  defp explain_exception("BadFunctionError", _),
    do: "Se intentó llamar como función algo que no es una función (¿falta `&` o un `fn`?)."

  defp explain_exception("Protocol.UndefinedError", msg) do
    cond do
      msg =~ "Enumerable" -> "Se usó Enum sobre un valor que no es una colección (¿`nil`? ¿un número? ¿una tupla?)."
      msg =~ "String.Chars" -> "Se intentó interpolar o convertir a string un valor que no se puede (por ejemplo un map o una tupla). Usá `inspect/1`."
      true -> "El valor no implementa el protocolo necesario para esa operación."
    end
  end

  defp explain_exception("RuntimeError", msg) do
    if msg =~ ~r/TODO|complet|implement/i,
      do: "Esta parte todavía no está implementada (el starter lanza este error a propósito).",
      else: "El código lanzó un error con `raise`."
  end

  defp explain_exception(_, _), do: nil

  defp capture(re, msg) do
    case Regex.run(re, msg) do
      [_, x | _] -> x
      _ -> "?"
    end
  end
end
