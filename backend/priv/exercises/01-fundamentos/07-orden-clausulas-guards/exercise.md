---
title: "Orden de cláusulas y guards con when"
type: find_bug
order: 6
main_file: lib/ticket_pricing.ex
---
## Enunciado

`TicketPricing.price/1` calcula el precio de una entrada según la edad:
- enteros negativos → `{:error, :invalid_age}`
- menores de 6 años (`0..5`) → `0`
- de 6 a 17 años → `1500`
- 65 años o más → `1000`
- adultos (`18..64`) → `3000`
- cualquier valor que **no sea entero** → `{:error, :invalid_age}`

El código actual tiene bugs de **orden de cláusulas** y de **guards** (por ejemplo, en Elixir `"hola" >= 65` es `true` porque todos los tipos son comparables con `<`/`>=` si no validás `is_integer/1`). Corregilo.

## Pista 1

Elixir evalúa las cláusulas de arriba hacia abajo. Además, operadores como `<` o `>=` comparan cualquier par de términos de distinto tipo (`number < atom < ...`), por lo que siempre conviene exigir `is_integer(age)` en los guards numéricos.

## Pista 2

Ordená primero `when not is_integer(age) or age < 0`, después `age < 6`, `age < 18`, `age >= 65` y finalmente adultos (o cubrí cada rango explícitamente con `is_integer(age)`).
