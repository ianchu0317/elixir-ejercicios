---
title: "Procesos"
summary: "spawn, buzón de mensajes, loop recursivo, registro, monitores, links y delegación."
readings:
  - title: "Apunte: Structs, módulos y procesos (rkFpXqZhbl)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/rkFpXqZhbl"
---
- **Procesos BEAM:** livianos y con memoria 100 % aislada. `spawn(fn -> ... end)` devuelve un `pid` sin bloquear; `send(dest, msg)` encola en el buzón (*mailbox*) del destinatario y sigue de largo.
- **`receive` selectivo y estado:** extrae el **primer mensaje del buzón que encaja** con sus patrones (los que no encajan quedan esperando en el buzón) y sostiene estado llamándose recursivamente en cola (`loop(nuevo_estado)`).
- **Correlación y nombres:** enviá `{op, self(), ref = make_ref()}` y esperá `{^ref, reply}` con `after timeout -> ...` para no mezclar respuestas viejas. `Process.register(pid, :nombre)` permite enviar a `:nombre`.
- **Fallas y cuellos de botella:** `Process.monitor(pid)` es unidireccional (entrega `{:DOWN, ref, :process, pid, reason}`). `spawn_link/1` es bidireccional (propaga crashes salvo `Process.flag(:trap_exit, true)`, que los convierte en `{:EXIT, pid, reason}`). Un servidor no debe hacer trabajo lento en su propio loop: debe delegarlo a workers monitoreados.

```elixir
ref = make_ref()
send(server, {:ping, self(), ref})
receive do
  {^ref, :pong} -> :ok
after
  1_000 -> {:error, :timeout}
end

# Monitorear un worker efímero sin caerse si falla
w = spawn(fn -> exit(:boom) end)
mref = Process.monitor(w)
receive do
  {:DOWN, ^mref, :process, ^w, reason} -> {:down, reason}
end
```
