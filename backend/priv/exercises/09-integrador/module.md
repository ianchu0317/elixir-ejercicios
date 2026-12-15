---
title: "Piezas clave para el TP"
summary: "Diez bloques independientes (5 a 15 min) para practicar cada mecanismo técnico antes de encarar el TP."
readings:
  - title: "Apunte: OTP — GenServer, Supervisor, Task y Registry (ByWloXU1Xe)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/ByWloXU1Xe"
  - title: "Apunte: WebSockets con Cowboy (DtdHJ6B6TtmPcTuKfdp6Ag)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/DtdHJ6B6TtmPcTuKfdp6Ag"
---
- **Objetivo del módulo:** no arma el TP ni impone su arquitectura; aísla **10 mecanismos puntuales** para que llegues con cada pieza probada (sumados a `Registry` y `DynamicSupervisor` ya ejercitados en `07-otp/09` y `07-otp/10`).
- **Dominio puro y colas:** invariante `capacity == available + reserved + sold`, reserva multi-ítem **todo o nada** y cola FIFO en $O(1)$ amortizado combinando `:queue` con `MapSet` para evitar usuarios duplicados.
- **Coordinación en `GenServer`:** serializar la última unidad bajo `Task.async_stream`, expirar reservas con `Process.send_after/3` (cancelando o ignorando timers viejos), liberar recursos al caer una sesión con `Process.monitor/1`, delegar pagos lentos a `Task` sin bloquear `handle_call` y garantizar **idempotencia** al confirmar.
- **Borde de infraestructura:** persistir snapshots atómicos en disco (`:erlang.term_to_binary/1` + `File.rename/2`) para sobrevivir reinicios del `Supervisor`, y exponer comandos JSON + broadcasts en Cowboy WebSocket.

```elixir
# Escritura atómica de estado en disco para sobrevivir crashes
tmp = path <> ".tmp"
File.write!(tmp, :erlang.term_to_binary(state))
File.rename!(tmp, path)

# Cola Erlang O(1) + MapSet anti-duplicados
q = :queue.in(user_id, :queue.new())
{{:value, next_user}, q2} = :queue.out(q)
```
