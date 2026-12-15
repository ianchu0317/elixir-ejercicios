---
title: "Reserva con rechazo total (todo o nada)"
type: complete
order: 2
main_file: lib/batch_reservation.ex
---
## Enunciado

Si un pedido solicita entradas de varias categorías a la vez (por ejemplo `%{"platea" => 2, "campo" => 3}`), la operación debe ser **atómica**: o alcanza el stock disponible en **todas** las categorías pedidas, o se rechaza el pedido completo sin tocar ninguna.

Completá `BatchReservation.hold(categories, request)`:
- `categories`: `%{cat_name => %{capacity: c, available: a, reserved: r, sold: s}}`.
- `request`: map no vacío `%{cat_name => qty}` con `qty > 0`.
- Si alguna categoría pedida no existe en `categories` → `{:error, :unknown_category}`.
- Si en alguna categoría `available < qty` → `{:error, :insufficient}` (devolviendo el error sin modificar `categories`).
- Si todas alcanzan → resta `qty` de `:available` y suma `qty` a `:reserved` en cada categoría pedida, devolviendo `{:ok, updated_categories}`.

## Pista 1

Validá primero todo el `request` antes de construir el nuevo map (primero existencia de categorías con `Enum.all?`, después disponibilidad con `Enum.all?`).

## Pista 2

Una vez validado, aplicá los cambios con `Enum.reduce(request, categories, fn {cat, qty}, acc -> Map.update!(acc, cat, fn s -> %{s | available: s.available - qty, reserved: s.reserved + qty} end) end)`.
