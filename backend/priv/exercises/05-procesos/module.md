---
title: "Procesos"
summary: "Procesos livianos de la BEAM, buzón de mensajes, loop con estado, registro y monitoreo."
readings:
  - title: "Apunte: Structs, módulos y procesos"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/rkFpXqZhbl"
---
## Procesos de la BEAM (no son hilos del SO)

Un proceso en Elixir es liviano (pocos KB), tiene **memoria aislada** (nada se comparte)
y se comunica **únicamente enviando mensajes**.

```elixir
pid = spawn(fn ->
  receive do
    {:ping, caller} -> send(caller, {:pong, self()})
  after
    1_000 -> :timeout
  end
end)

send(pid, {:ping, self()})
```

- `spawn/1` crea un proceso nuevo y devuelve su `pid` inmediatamente.
- `send(dest, msg)` deposita `msg` en el **buzón** (*mailbox*) del destinatario y **no bloquea**.
- `receive` saca del buzón el **primer mensaje que encaje** con alguno de sus patrones; si ninguno encaja todavía, espera (hasta `after`, si lo hay).

## Estado sin mutación: el loop recursivo

Como los datos son inmutables, un proceso mantiene estado pasándolo como argumento a la
próxima llamada recursiva de su loop (optimizada por *tail call*, no consume pila):

```elixir
defp loop(count) do
  receive do
    {:inc, caller, ref} ->
      next = count + 1
      send(caller, {ref, next})
      loop(next)
  end
end
```

Como el proceso atiende **un mensaje por vez**, todas las operaciones sobre `count` quedan
**serializadas**: aunque 100 clientes envíen `:inc` al mismo tiempo, nunca hay dos
lecturas/escrituras pisándose.

## Correlación de respuestas con `make_ref/0`

Si incluís `ref = make_ref()` en el pedido y esperás `{^ref, respuesta}` (con pin `^`),
te asegurás de no confundir la respuesta con mensajes viejos que hayan quedado en tu buzón.

## Nombres y supervisión básica

- `Process.register(pid, :mi_servidor)` permite enviar mensajes usando el átomo `:mi_servidor` en vez del `pid`.
- `ref = Process.monitor(pid)` es unidireccional: si `pid` termina, recibís `{:DOWN, ^ref, :process, ^pid, reason}` sin caerte vos.
- `Process.link(pid)` es bidireccional: si uno muere con error, el otro también (salvo que haga `Process.flag(:trap_exit, true)`).
