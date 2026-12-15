---
title: "Dispensador de cupos concurrente (proceso a mano)"
type: implement
order: 7
main_file: lib/quota_server.ex
timeout_ms: 10000
---
## Enunciado

Antes de usar `GenServer`, conviene construir un servidor con estado **a mano** con `spawn`,
`send` y `receive` para entender qué pasa por debajo.

Vas a implementar `QuotaServer`: un proceso que administra una cantidad limitada de cupos
(por ejemplo, lugares disponibles para inscribirse a un taller) y atiende pedidos de muchos
procesos al mismo tiempo **sin entregar jamás más cupos de los que hay**.

### API pública a implementar

- `start(initial)` (con `initial >= 0`): crea el proceso servidor con `spawn/1` y devuelve su `pid`.
- `claim(server, amount \\ 1)` (con `amount > 0`): intenta tomar `amount` cupos.
  - Si alcanzan los cupos disponibles, los descuenta y devuelve `{:ok, remaining}` (cuántos quedan después de descontar).
  - Si **no** alcanzan (por ejemplo quedan 2 y piden 3, o quedan 0), **no descuenta nada** y devuelve `{:error, :sold_out}`.
- `release(server, amount \\ 1)` (con `amount > 0`): devuelve `amount` cupos al disponible y responde `:ok`.
- `available(server)`: devuelve la cantidad actual de cupos disponibles (un entero).

### Requisitos de comunicación

1. Las funciones `claim`, `release` y `available` se ejecutan en el proceso **cliente**: deben
   enviarle un mensaje al `server` incluyendo `self()` y una referencia única (`make_ref/0`),
   y esperar la respuesta con `receive` y un timeout `after 2_000 -> exit(:timeout)`.
2. Usá el operador pin `^ref` al recibir la respuesta para no mezclar mensajes.
3. Si al servidor le llega cualquier mensaje desconocido, debe **ignorarlo** y seguir corriendo
   con el mismo estado (no bloquearse ni caerse).

Los tests van a lanzar decenas de procesos compitiendo al mismo tiempo por los últimos cupos.

## Pista 1

Separalo en dos partes bien distintas dentro del mismo módulo:
- las funciones cliente (`claim`, `release`, `available`), que arman un mensaje `{op, self(), ref, ...}`, hacen `send(server, ...)` y esperan `{^ref, reply}`;
- la función privada `loop(available)`, que vive dentro del proceso creado por `spawn` y usa `receive` para atender un mensaje y volver a llamarse con el nuevo `available`.

## Pista 2

Podés concentrar el ida y vuelta cliente-servidor en un helper privado:

```elixir
defp call(server, payload) do
  ref = make_ref()
  send(server, {payload, self(), ref})

  receive do
    {^ref, reply} -> reply
  after
    2_000 -> exit(:timeout)
  end
end
```

En `loop(available)`, agregá una última cláusula `_other -> loop(available)` para descartar mensajes inesperados sin frenar el servidor.

## Pista 3

```elixir
def start(initial) when is_integer(initial) and initial >= 0 do
  spawn(fn -> loop(initial) end)
end

def claim(server, amount \\ 1) when is_integer(amount) and amount > 0 do
  call(server, {:claim, amount})
end

def release(server, amount \\ 1) when is_integer(amount) and amount > 0 do
  call(server, {:release, amount})
end

def available(server), do: call(server, :available)

defp loop(avail) do
  receive do
    {{:claim, n}, caller, ref} when n <= avail ->
      next = avail - n
      send(caller, {ref, {:ok, next}})
      loop(next)

    {{:claim, _n}, caller, ref} ->
      send(caller, {ref, {:error, :sold_out}})
      loop(avail)

    # completá {:release, n}, :available y el caso por defecto _
  end
end
```
