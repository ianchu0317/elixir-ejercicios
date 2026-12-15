---
title: "Caso base y paso recursivo sobre tuplas y maps"
type: complete
order: 2
main_file: lib/list_metrics.ex
---
## Enunciado

Completá `ListMetrics` usando **recursión y pattern matching en cabezas de función** (sin `Enum`):

- `sum_pairs/1`: recibe una lista de tuplas `{a, b}` y devuelve la suma de todos los `a + b` (`[]` → `0`).
- `count_adults/1`: recibe una lista de maps con `:age` y cuenta cuántos tienen `age >= 18`.

## Pista 1

Desestructurá la cabeza directamente en la firma: `def sum_pairs([{a, b} | rest])` y `def count_adults([%{age: age} | rest])`.

## Pista 2

En `count_adults/1` podés usar dos cláusulas para la lista no vacía: una con `when age >= 18` que sume `1 + count_adults(rest)` y otra que siga con `count_adults(rest)`.
