## ¿Qué diferencia hay entre `x = 5` en Elixir y en un lenguaje imperativo?
En Elixir `=` es el operador de *match*: intenta hacer encajar la forma de la derecha con el patrón de la izquierda y, si hay variables, las liga. No “guarda en una caja” que después se modifica: el valor `5` es inmutable. Por eso `5 = x` también es válido (si `x` vale 5).

## ¿Para qué sirve el operador pin `^`?
Para usar el valor **actual** de una variable dentro de un patrón, en lugar de religarla. `^expected = actual` falla con `MatchError` si son distintos.

## ¿Qué pasa si ninguna cláusula de una función acepta los argumentos?
Se lanza `FunctionClauseError`. Las cláusulas se prueban en orden de arriba hacia abajo, junto con sus guards.
