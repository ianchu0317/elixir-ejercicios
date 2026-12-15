---
title: "Leer un test de ExUnit: setup, assert y refute"
type: find_bug
order: 2
show_tests: true
main_file: lib/seat_checker.ex
---
## Enunciado

Abrí la pestaña 🔒 `test/seat_checker_test.exs` (a la derecha) y leé cómo está armada la suite con `setup`, `describe`, `assert` y `refute`.

Después ejecutá los tests, mirá los paneles **Obtuvo / Esperaba** y corregí los dos bugs de `SeatChecker` en `lib/seat_checker.ex` para que toda la suite pase.

## Pista 1

Leé el `setup` del test: `:vip_seats` es una lista de butacas bloqueadas para VIP y `:taken` son las ya ocupadas. `can_book?/2` debe devolver `false` si la butaca está en `:taken` **o** en `:vip_seats`.

## Pista 2

En `reserve/2`, cuando `can_book?/2` da `true`, el test espera `{:ok, nuevo_hall}` con `seat` agregado a `hall.taken`; cuando da `false`, espera `{:error, :unavailable}` (no `:taken`).
