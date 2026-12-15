---
title: "GenServer bajo concurrencia: solo uno gana la última unidad"
type: implement
order: 4
main_file: lib/last_ticket_box.ex
---
## Enunciado

Implementá `LastTicketBox` (`GenServer`) que administra el stock de un evento (`%{available: n, buyers: %{}}`):

- `start_link(stock)` (con `stock >= 0`).
- `buy(srv, user, qty \\ 1)` (`qty > 0`):
  - si `user` ya compró antes en esta boletería → `{:error, :duplicate_buyer}` (sin descontar);
  - si `available < qty` → `{:error, :sold_out}` (sin descontar);
  - si alcanza → descuenta `qty`, registra `user => qty` en `buyers` y devuelve `{:ok, remaining}`.
- `snapshot(srv)`: devuelve `%{available: available, buyers: buyers}`.

Los tests ejecutan docenas de compradores concurrentes con `Task.async_stream/3` peleando por la última entrada.

## Pista 1

Como `GenServer` procesa un `handle_call` por vez, toda la verificación (`Map.has_key?(state.buyers, user)` y `state.available >= qty`) más la actualización ocurren de forma atómica sin locks.

## Pista 2

Verificá primero `Map.has_key?(state.buyers, user)`, segundo `state.available < qty` y recién en el caso válido actualizá ambos campos en el nuevo estado.
