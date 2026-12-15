---
title: "Process.monitor: liberar cupos cuando muere el proceso dueño"
type: implement
order: 6
main_file: lib/session_lease.ex
---
## Enunciado

Si una reserva o turno de compra está atado al proceso de conexión WebSocket del usuario y esa conexión se cae, el servidor debe liberar sus cupos inmediatamente sin esperar minutos al TTL.

Implementá `SessionLease` (`GenServer`):
- `start_link(capacity)`: arranca con `available: capacity` y leases activos vacíos.
- `acquire(srv, qty)` (`qty > 0`, el dueño es el proceso que llama: `{caller_pid, _tag} = from`):
  - si el `caller_pid` ya tiene un lease activo → `{:error, :already_holding}`;
  - si `available < qty` → `{:error, :insufficient}`;
  - si alcanza → descuenta `qty`, monitorea a `caller_pid` con `Process.monitor(caller_pid)` y devuelve `:ok`.
- `release(srv)` (el dueño es `caller_pid`):
  - si `caller_pid` tenía un lease, desactiva su monitor (`Process.demonitor(mref, [:flush])`), devuelve `qty` a `available` y responde `:ok`;
  - si no tenía lease → `{:error, :no_lease}`.
- Si un proceso dueño termina o crashea sin llamar `release/1`, `handle_info({:DOWN, mref, :process, pid, _reason}, state)` devuelve automáticamente su `qty` a `available`.
- `available(srv)`: devuelve el entero `available`.

## Pista 1

Guardá `leases: %{owner_pid => {qty, mref}}` (o un segundo map `by_ref: %{mref => owner_pid}`, o buscá por `pid` directamente en `leases` ya que `{:DOWN, mref, :process, pid, _}` te trae tanto `mref` como `pid`!).

## Pista 2

Como `{:DOWN, _mref, :process, pid, _reason}` incluye `pid`, `Map.pop(state.leases, pid)` encuentra `{qty, _mref}` en $O(1)$ sin necesitar un índice extra.
