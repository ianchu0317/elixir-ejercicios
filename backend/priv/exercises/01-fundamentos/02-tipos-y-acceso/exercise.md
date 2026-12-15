---
title: "Tuplas, listas [h | t] y lectura de maps"
type: predict
order: 1
main_file: prediccion.txt
readonly:
  - lib/basic_types_demo.ex
---
## Enunciado

Leé `lib/basic_types_demo.ex` y escribí en `prediccion.txt` las **5 líneas exactas** que imprime `BasicTypesDemo.run/0` (una por línea, con el formato de `IO.inspect/1`).

Recordá: `elem(tupla, i)` usa índice desde `0`; `[0 | lista]` agrega adelante; `map[:clave]` devuelve `nil` si la clave no existe.

## Pista 1

En `{:ok, 250, :ars}`, el índice `0` es `:ok` y el `1` es `250`. En `[10, 20, 30]`, `hd/1` devuelve el primer elemento y `tl/1` la lista con el resto.

## Pista 2

Las 5 líneas siguen el formato literal de Elixir: un número, una lista `[...]`, otra lista `[0, ...]`, un string entre comillas dobles `"..."` y `nil`.
