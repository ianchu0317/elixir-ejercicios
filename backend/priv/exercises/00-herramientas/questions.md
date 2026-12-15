## ¿Por qué `IO.inspect/2` se prefiere a `IO.puts/1` para depurar un pipeline?
Porque `IO.puts/1` solo acepta texto y devuelve `:ok` (rompiendo el siguiente paso del `|>`), mientras que `IO.inspect/2` acepta cualquier término Elixir y lo devuelve intacto.

## ¿El bloque `setup` comparte estado mutable entre distintos `test`?
No: `setup` se ejecuta de nuevo antes de cada `test` en su propio proceso de ExUnit, y además los datos pasados en el contexto son inmutables.

## ¿Qué diferencia hay entre `assert left == right` y `assert {:ok, x} = f()`?
`==` compara igualdad de valores; `=` dentro de `assert` hace *pattern matching*, liga `x` para el resto del test y si no encaja muestra exactamente qué estructura devolvió `f()`.
