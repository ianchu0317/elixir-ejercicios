---
title: "DynamicSupervisor + Registry: salas bajo demanda"
type: implement
order: 10
main_file: lib/room_cluster.ex
---
## Enunciado

Este patrón es el corazón de un sistema multi-evento o multi-sala en OTP: un `Supervisor` raíz que arranca un `Registry` y un `DynamicSupervisor`, permitiendo abrir procesos `RoomServer` a pedido.

Implementá `RoomCluster`:
- `start_link(opts)`: recibe `[registry: reg_name, dyn_sup: sup_name]` e inicia un `Supervisor` (`:one_for_all`) con dos hijos:
  1. `{Registry, keys: :unique, name: reg_name}`
  2. `{DynamicSupervisor, strategy: :one_for_one, name: sup_name}`
- `ensure_room(sup_name, reg_name, room_id, capacity)`: inicia un `RoomCluster.Room` bajo `DynamicSupervisor.start_child/2` registrado en `reg_name` con clave `room_id`. Si la sala ya estaba iniciada (`{:error, {:already_started, pid}}`), igual devuelve `{:ok, pid}` (idempotente).
- `join(reg_name, room_id, user)`: agrega `user` al `MapSet` de ocupantes de esa sala si `MapSet.size(occupants) < capacity`, devolviendo `:ok` o `{:error, :full}`.
- `occupants(reg_name, room_id)`: devuelve la cantidad actual de ocupantes (`integer`).

## Pista 1

En `RoomCluster.Room`, usá `use GenServer` (cuyo `restart` por defecto es `:permanent`, así si una sala crashea `DynamicSupervisor` la vuelve a levantar registrada bajo el mismo `room_id`).

## Pista 2

En `ensure_room/4`:
```elixir
spec = {RoomCluster.Room, {reg_name, room_id, capacity}}
case DynamicSupervisor.start_child(sup_name, spec) do
  {:ok, pid} -> {:ok, pid}
  {:error, {:already_started, pid}} -> {:ok, pid}
end
```
