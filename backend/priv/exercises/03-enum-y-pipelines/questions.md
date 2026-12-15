## ¿Por qué se escribe `f.(x)` con punto para una función anónima y `doble(x)` sin punto?
En Elixir una variable local (`f`) y una función nombrada del módulo (`f/1`) viven en espacios distintos; el punto `f.(x)` deja explícito que estás invocando el valor funcional guardado en la variable `f`.

## ¿Qué orden tienen los parámetros del callback en `Enum.reduce/3`?
`fn elemento, acumulador -> nuevo_acumulador end`: primero el elemento actual de la colección y segundo el acumulador.

## ¿Por qué conviene que el dato principal sea el primer argumento de una función?
Porque `x |> foo(a, b)` se traduce exactamente a `foo(x, a, b)`. Si la colección o estructura va primera, la función encaja de forma natural en cualquier pipeline.
