---
title: "Cliente resiliente ante servidor muerto o colgado"
type: implement
order: 5
main_file: lib/safe_client.ex
---
## Enunciado

Si hacés `send(pid, {op, self(), ref})` contra un `pid` que **ya murió** o que **crashea en mitad del pedido**, `send/2` no lanza error: tu cliente se queda bloqueado hasta agotar todo el `timeout_ms` aunque el servidor ya no exista.

Implementá `SafeClient.call(server_pid, payload, timeout_ms \\ 500)`:
1. Monitoreá `server_pid` con `mref = Process.monitor(server_pid)`.
2. Enviale `{payload, self(), ref}` (con `ref = make_ref()`).
3. Esperá la respuesta:
   - `{^ref, reply}` → desactivá el monitor con `Process.demonitor(mref, [:flush])` y devolvé `{:ok, reply}`.
   - `{:DOWN, ^mref, :process, ^server_pid, _reason}` → devolvé de inmediato `{:error, :server_down}` (sin esperar el timeout).
   - `after timeout_ms` → desactivá el monitor con `Process.demonitor(mref, [:flush])` y devolvé `{:error, :timeout}`.

*(Dato: esto es exactamente lo que `GenServer.call/3` hace por vos en el Módulo 7).*

## Pista 1

Si `server_pid` ya estaba muerto antes de `Process.monitor(server_pid)`, la BEAM deposita instantáneamente `{:DOWN, mref, :process, server_pid, :noproc}` en tu buzón.

## Pista 2

No olvides `Process.demonitor(mref, [:flush])` tanto en la rama exitosa como en `after timeout_ms`, para que no queden mensajes `:DOWN` viejos en el buzón si el servidor muere más tarde.
