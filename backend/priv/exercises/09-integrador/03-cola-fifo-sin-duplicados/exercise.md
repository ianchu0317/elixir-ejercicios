---
title: "Cola de espera FIFO con :queue y MapSet sin duplicados"
type: complete
order: 3
main_file: lib/waiting_room.ex
---
## Enunciado

Para una fila virtual justa no conviene `list ++ [user]` ($O(n)$). El módulo `:queue` de Erlang encola y desencola en $O(1)$ amortizado, y un `MapSet` evita que el mismo usuario se anote dos veces.

Completá `WaitingRoom` (estructura pura `%{q: :queue.new(), members: MapSet.new()}`):
- `new/0`: cola vacía.
- `enqueue(room, user)`:
  - si `user` ya está en la fila → devuelve `{:already_queued, room}` sin volver a meterlo;
  - si no estaba → lo encola al final con `:queue.in(user, room.q)`, lo agrega a `members` y devuelve `{:ok, updated_room}`.
- `position(room, user)`: devuelve `{:ok, pos_base_1}` (`1` para el primero en salir) o `:not_found` si no está.
- `pop_next(room)`:
  - si está vacía → `{:empty, room}`;
  - si hay gente → saca el primero con `:queue.out(room.q)`, lo borra de `members` y devuelve `{:ok, user, updated_room}`.

## Pista 1

`:queue.to_list(room.q)` devuelve la lista en orden de salida (del primero al último): podés usar `Enum.find_index(list, &(&1 == user))` sumando `1` cuando `MapSet.member?(room.members, user)` es `true`.

## Pista 2

`:queue.out(room.q)` devuelve `{{:value, user}, next_q}` cuando hay elementos o `{:empty, next_q}` cuando está vacía.
