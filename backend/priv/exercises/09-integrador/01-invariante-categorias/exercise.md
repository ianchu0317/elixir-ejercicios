---
title: "Invariante puro de stock por categoría"
type: find_bug
order: 1
main_file: lib/stock_invariant.ex
---
## Enunciado

`StockInvariant.valid_categories?(categories)` recibe un map de categorías:
`%{"campo" => %{capacity: 100, available: 70, reserved: 20, sold: 10}, ...}`.

Debe devolver `true` **únicamente** si el map no está vacío y **todas** las categorías cumplen a la vez:
1. `capacity`, `available`, `reserved` y `sold` son enteros **mayores o iguales a 0** (`capacity >= 0`, `available >= 0`, `reserved >= 0`, `sold >= 0`).
2. `capacity == available + reserved + sold`.

La implementación actual deja pasar dos casos rotos clásicos (contadores negativos que se compensan entre sí, como `available: -5, reserved: 15`, y maps vacíos `%{}`). Encontrá y corregí los bugs.

## Pista 1

`100 == -5 + 15 + 90` da `true` aritméticamente, aunque `available: -5` representa sobreventa ilegal.

## Pista 2

Verificá `categories != %{}` y en cada categoría exigí que los cuatro campos sean enteros `>= 0` además de `cat.capacity == cat.available + cat.reserved + cat.sold`.
