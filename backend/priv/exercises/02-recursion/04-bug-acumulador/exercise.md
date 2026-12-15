---
title: "Bug de acumulador: valor neutro y orden invertido"
type: find_bug
order: 4
main_file: lib/buggy_accumulator.ex
---
## Enunciado

`BuggyAccumulator` tiene dos funciones *tail-recursive* con errores típicos:

1. `sum/1`: suma una lista de enteros, pero devuelve un valor desplazado incluso para `[]`.
2. `double_all/1`: multiplica cada número por 2 usando un acumulador, pero devuelve la lista **al revés**.

Corregí ambos bugs manteniendo las funciones *tail-recursive* (sin `Enum`).

## Pista 1

El acumulador inicial de una suma debe ser el elemento neutro de `+` (`0`, no `1`). Y al empujar elementos con `[h * 2 | acc]` el último procesado queda primero.

## Pista 2

Agregá una función auxiliar *tail-recursive* `rev(list, acc)` (o invertí `acc` en el caso base `do_double([], acc)`) para devolver los elementos en su orden original.
