---
title: "Implementar map y filter usando solo Enum.reduce"
type: implement
order: 6
main_file: lib/reduce_builders.ex
---
## Enunciado

`Enum.reduce/3` puede expresar casi cualquier operación sobre listas. Implementá en `ReduceBuilders` **sin llamar a `Enum.map/2` ni a `Enum.filter/2`** (solo `Enum.reduce/3` y `Enum.reverse/1`):

- `map_via_reduce(list, fun)`
- `filter_via_reduce(list, pred)`

## Pista 1

En cada paso del `reduce`, empujá al acumulador con `[nuevo | acc]` y al salir del `reduce` aplicá `|> Enum.reverse()`.

## Pista 2

En `filter_via_reduce/2`, dentro del callback: `if pred.(x), do: [x | acc], else: acc`.
