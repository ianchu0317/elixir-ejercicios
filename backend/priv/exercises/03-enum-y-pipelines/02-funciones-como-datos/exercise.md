---
title: "Funciones como argumentos y closures"
type: complete
order: 2
main_file: lib/higher_order.ex
---
## Enunciado

Completá `HigherOrder`:

- `apply_twice(x, fun)`: aplica `fun` a `x`, y vuelve a aplicar `fun` al resultado.
- `discount_fn(percent)`: **devuelve una función anónima** de 1 argumento `price` que calcula `round(price * (100 - percent) / 100)`.

## Pista 1

Las funciones anónimas capturan las variables de su entorno (*closure*): dentro de `fn price -> ... end` podés usar `percent`.

## Pista 2

En `apply_twice/2` escribí `fun.(fun.(x))`. En `discount_fn/1` devolvé `fn price -> round(price * (100 - percent) / 100) end`.
