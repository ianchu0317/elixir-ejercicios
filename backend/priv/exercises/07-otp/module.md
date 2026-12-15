---
title: "OTP: GenServer, Supervisores, Task y Registry"
summary: "Abstracciones estándar de concurrencia, tolerancia a fallos y descubrimiento dinámico en la BEAM."
readings:
  - title: "Apunte: OTP — GenServer, Supervisor, Task, Agent y Registry (ByWloXU1Xe)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/ByWloXU1Xe"
---
- **`GenServer`:** estandariza el loop con estado (`init/1`), pedidos sincrónicos con ref+monitor (`handle_call/3` → `{:reply, resp, next}` o `{:noreply, next}` + `GenServer.reply/2`), avisos asincrónicos (`handle_cast/2` → `{:noreply, next}`) y mensajes crudos/timers (`handle_info/2`).
- **Atajos útiles:** `Agent` envuelve estado simple sin protocolo complejo; `Task.async/await` paraleliza cómputo o I/O efímero (clave para **no bloquear** un `GenServer`).
- **`Supervisor`:** vigila hijos linkeados y los reinicia al estado de `init/1` (con un **PID nuevo**) según `:one_for_one`, `:one_for_all` o `:rest_for_one`.
- **`Registry` + `DynamicSupervisor`:** `Registry` (`keys: :unique`) permite nombrar procesos con cualquier término vía `{:via, Registry, {MiReg, {:room, id}}}` (sin agotar átomos) y los desregistra al morir; `DynamicSupervisor` arranca esos procesos bajo demanda.

```elixir
# GenServer + Registry con tupla :via
def via(reg, id), do: {:via, Registry, {reg, id}}
def start_link({reg, id, stock}), do: GenServer.start_link(__MODULE__, stock, name: via(reg, id))

@impl true
def init(stock), do: {:ok, stock}

@impl true
def handle_call(:take, _from, n) when n > 0, do: {:reply, {:ok, n - 1}, n - 1}
def handle_call(:take, _from, 0), do: {:reply, {:error, :empty}, 0}
```
