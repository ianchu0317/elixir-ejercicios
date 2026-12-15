---
title: "Registry y tuplas {:via, Registry, ...}"
type: complete
order: 9
main_file: lib/named_session.ex
---
## Enunciado

Para tener un `GenServer` por evento, sala o usuario identificado por un **string** (sin convertir strings de entrada en átomos), OTP ofrece `Registry`.

Completá `NamedSession`:
- `via(registry, session_id)`: devuelve la tupla estándar `{:via, Registry, {registry, session_id}}`.
- `start_link(registry, session_id, initial_data)`: inicia el `GenServer` registrado con `name: via(registry, session_id)`.
- `lookup(registry, session_id)`: usa `Registry.lookup(registry, session_id)` y devuelve `{:ok, pid}` si está vivo o `:error` si no existe.
- `put_value(registry, session_id, k, v)` y `get_value(registry, session_id, k)`: operan sobre el map de estado del `GenServer` direccionándolo directamente con `via(registry, session_id)` (¡sin buscar el PID a mano!).

## Pista 1

`Registry.lookup(registry, key)` devuelve `[{pid, _value}]` cuando existe en un `Registry` con `keys: :unique`, o `[]` cuando no existe (o cuando el proceso murió).

## Pista 2

`GenServer.call(via(registry, session_id), {:get, k})` resuelve el PID automáticamente a través del `Registry`.
