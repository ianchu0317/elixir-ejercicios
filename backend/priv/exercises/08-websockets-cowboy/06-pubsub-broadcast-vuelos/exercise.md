---
title: "Broadcast en vivo: GenServer + Registry (:duplicate) + Cowboy WS"
type: implement
order: 6
main_file: lib/flight_live_board.ex
---
## Enunciado

Siguiendo el caso central del apunte de Cowboy: un tablero de vuelos en tiempo real donde varios clientes WebSocket se suscriben a códigos de vuelo y reciben cambios empujados desde un `GenServer`.

Implementá `FlightLiveBoard`:
- `start_link(opts)`: recibe `[port: port, listener: ref, registry: reg_name, board: board_name]`.
  1. Asegura `:cowboy` iniciado.
  2. Arranca un `Registry` con **`keys: :duplicate`** y nombre `reg_name` (permite que muchos procesos WebSocket se suscriban bajo la misma clave `flight_code`).
  3. Arranca un `GenServer` (`board_name`) que guarda `%{flights: %{code => status}, registry: reg_name}`.
  4. Levanta Cowboy en `port` con la ruta `"/ws/flights/:code"`.
- Cuando un cliente abre `/ws/flights/:code`:
  - En `websocket_init`, se suscribe en `reg_name` bajo la clave `code` (`Registry.register(reg_name, code, nil)`).
- `update_flight(board_name, code, new_status)`:
  - Actualiza el estado en el `GenServer` y hace broadcast con `Registry.dispatch(reg_name, code, fn entries -> ... end)` enviando `{:flight_updated, code, new_status}` a cada `pid` suscripto a ese `code`.
  - Cada WebSocket suscripto transforma ese mensaje en `websocket_info/2` enviando el frame JSON:
    `{"type" => "flight_updated", "payload" => %{"code" => code, "status" => new_status}}`.
- `get_status(board_name, code)`: devuelve `{:ok, status}` o `:error`.

## Pista 1

Un `Registry` con `keys: :duplicate` permite múltiples procesos bajo la misma clave y limpia automáticamente cualquier conexión WebSocket cuando se desconecta:
```elixir
Registry.dispatch(reg, code, fn entries ->
  for {pid, _} <- entries, do: send(pid, {:flight_updated, code, new_status})
end)
```

## Pista 2

En `stop(listener_ref)` frená el listener con `:cowboy.stop_listener(listener_ref)`. Para supervisar `Registry` + `GenServer` prolijamente desde `start_link/1`, podés envolver ambos en un `Supervisor` (`:one_for_one`) y en su `init` (o después de `Supervisor.start_link`) llamar `:cowboy.start_clear/3`, devolviendo `{:ok, sup_pid}`.
