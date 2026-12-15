---
title: "Construir listas recursivamente: map y filter propios"
type: implement
order: 3
main_file: lib/recursive_lists.ex
---
## Enunciado

Implementá desde cero en `RecursiveLists` (sin usar el módulo `Enum`):

- `my_map(list, fun)`: aplica `fun.(elem)` a cada elemento conservando el orden.
- `my_filter(list, pred)`: devuelve una nueva lista solo con los elementos donde `pred.(elem)` devuelve `true`, conservando el orden.

> Recordatorio: las funciones anónimas se invocan con punto: `fun.(h)`.

## Pista 1

En ambas funciones el caso base `[]` devuelve `[]`. Para `[h | t]` en `my_map`, el nuevo primer elemento es `fun.(h)` y la cola es `my_map(t, fun)`.

## Pista 2

En `my_filter([h | t], pred)`: si `pred.(h)` es verdadero devolvés `[h | my_filter(t, pred)]`; si no, devolvés `my_filter(t, pred)`.
