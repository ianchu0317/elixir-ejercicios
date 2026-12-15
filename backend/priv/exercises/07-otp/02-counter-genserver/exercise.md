---
title: "CounterServer con GenServer (call y cast)"
type: complete
order: 2
main_file: lib/counter_server.ex
---
## Enunciado

Completá `CounterServer` usando `use GenServer`:

- `start_link(initial \\ 0)`: inicia el `GenServer` con entero `initial`.
- `value(srv)` (`call`): devuelve el valor actual.
- `increment(srv, amount \\ 1)` (`call`, `amount > 0`): suma `amount` y devuelve el nuevo valor.
- `decrement(srv, amount \\ 1)` (`call`, `amount > 0`): si `state >= amount`, resta `amount` y devuelve `{:ok, nuevo_valor}`; si no alcanza, **no cambia el estado** y devuelve `{:error, :underflow}`.
- `reset(srv)` (`cast`): vuelve el contador a `0` de forma asincrónica.

## Pista 1

Recordá los formatos de retorno de los callbacks:
- `init(arg)` → `{:ok, state}`
- `handle_call(msg, from, state)` → `{:reply, respuesta, nuevo_state}`
- `handle_cast(msg, state)` → `{:noreply, nuevo_state}`

## Pista 2

En `handle_call({:decrement, n}, _from, count)`: si `count >= n` devolvé `{:reply, {:ok, count - n}, count - n}`; si no, `{:reply, {:error, :underflow}, count}`.
