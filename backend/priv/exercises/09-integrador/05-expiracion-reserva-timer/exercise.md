---
title: "Expirar reservas con Process.send_after y handle_info"
type: implement
order: 5
main_file: lib/expiring_holds.ex
---
## Enunciado

Implementá `ExpiringHolds` (`GenServer`) para reservas temporales con vencimiento automático:

- `start_link(initial_stock)`: arranca con `available: initial_stock, reserved: 0, sold: 0` y un map `holds: %{}`.
- `reserve(srv, qty, ttl_ms)` (`qty > 0`):
  - si `available < qty` → `{:error, :insufficient}`;
  - si alcanza → genera un `hold_id` único (ej. entero incremental o referencia), mueve `qty` de `available` a `reserved`, programa `Process.send_after(self(), {:expire, hold_id}, ttl_ms)` y devuelve `{:ok, hold_id}`.
- `confirm(srv, hold_id)`:
  - si `hold_id` sigue `:pending`, cancela su timer (`Process.cancel_timer/1`), mueve `qty` de `reserved` a `sold`, marca la reserva como `:confirmed` y devuelve `:ok`;
  - si ya expiró → `{:error, :expired}`;
  - si no existe → `{:error, :not_found}`.
- En `handle_info({:expire, hold_id}, state)`:
  - si la reserva sigue `:pending`, pasa a `:expired` y devuelve `qty` de `reserved` a `available`;
  - si ya había sido `:confirmed` (el mensaje ya estaba en el buzón), no toca los contadores.
- `counts(srv)`: devuelve `%{available: a, reserved: r, sold: s}`.

## Pista 1

Guardá en `holds[hold_id]` un map `%{qty: qty, status: :pending, timer_ref: timer_ref}` donde `timer_ref = Process.send_after(self(), {:expire, hold_id}, ttl_ms)`.

## Pista 2

Incluso llamando `Process.cancel_timer(timer_ref)` al confirmar, el mensaje `{:expire, hold_id}` pudo haber entrado al buzón un microsegundo antes: por eso `handle_info` solo debe devolver stock si `hold.status == :pending`.
