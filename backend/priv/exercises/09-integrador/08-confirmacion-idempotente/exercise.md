---
title: "Idempotencia: confirmar dos veces la misma reserva no duplica la compra"
type: find_bug
order: 8
main_file: lib/idempotent_orders.ex
---
## Enunciado

`IdempotentOrders` permite crear una reserva (`reserve(srv, user, qty)`) y luego confirmarla (`confirm(srv, res_id)`), emitiendo `{:ok, receipt}` donde `receipt` es `%{ticket_code: "T-<res_id>", qty: qty}`.

¿Cuál es el bug? Si el cliente reintenta `confirm(srv, res_id)` sobre una reserva que **ya fue confirmada**, el código actual vuelve a sumar `qty` a `sold`, vuelve a restar `qty` de `reserved` (¡dejando `reserved` negativo!) y genera un código nuevo en vez de devolver el mismo `receipt` original.

Corregilo para que:
1. Confirmar una reserva `:pending` mueva `qty` de `reserved` a `sold`, guarde su `receipt` y devuelva `{:ok, receipt}`.
2. Confirmar **otra vez** esa misma `res_id` ya confirmada sea **idempotente**: devuelva exactamente `{:ok, receipt}` sin tocar `reserved`, `sold` ni `next_ticket`.
3. Si `res_id` no existe, devuelva `{:error, :not_found}`.

## Pista 1

Guardá el `receipt` dentro del registro de la reserva cuando pasa de `:pending` a `{:confirmed, receipt}` (o `%{status: :confirmed, receipt: receipt}`).

## Pista 2

En `handle_call({:confirm, res_id}, _from, state)` agregá la rama para reservas ya confirmadas que devuelve `{:reply, {:ok, receipt}, state}` sin modificar contadores.
