---
title: "WebSockets con Cowboy"
summary: "Un proceso por conexión, protocolo JSON y broadcast en vivo con Registry + GenServer."
readings:
  - title: "Apunte: WebSockets con Cowboy en Elixir (DtdHJ6B6TtmPcTuKfdp6Ag)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/DtdHJ6B6TtmPcTuKfdp6Ag"
---
- **Modelo de procesos:** Cowboy atiende cada conexión WebSocket en **su propio proceso BEAM**. Si un cliente manda basura o se desconecta, no afecta a las demás conexiones.
- **Arranque y ruteo:** `:cowboy_router.compile([{:_, [{"/ws/:topic", MyHandler, init_opts}]}])` y `:cowboy.start_clear(listener_ref, [{:port, port}], %{env: %{dispatch: dispatch}})`.
- **Callbacks de `@behaviour :cowboy_websocket`:**
  - `init(req, opts)` corre en el handshake HTTP; leés bindings/query (`:cowboy_req.binding(:topic, req)`) y devolvés `{:cowboy_websocket, req, initial_state}` para hacer upgrade.
  - `websocket_init(state)` corre **ya dentro del proceso WS** (lugar ideal para `Registry.register/3` o enviar bienvenida).
  - `websocket_handle({:text, bin}, state)` procesa frames del cliente; `websocket_info(msg, state)` recibe mensajes Erlang de otros procesos (`send/2`, timers, broadcasts).
  - Retornos: `{:ok, next_state}` (sin enviar frames), `{[{:text, json}], next_state}` (o `{:reply, {:text, json}, next_state}`) y `{[:close], state}` para cerrar.

```elixir
@behaviour :cowboy_websocket

@impl true
def init(req, reg), do: {:cowboy_websocket, req, %{reg: reg, topic: :cowboy_req.binding(:topic, req)}}

@impl true
def websocket_init(state) do
  {:ok, _} = Registry.register(state.reg, state.topic, nil)
  {[{:text, Jason.encode!(%{type: "joined", payload: state.topic})}], state}
end

@impl true
def websocket_handle({:text, raw}, state), do: {[{:text, raw}], state}

@impl true
def websocket_info({:broadcast, payload}, state), do: {[{:text, Jason.encode!(payload)}], state}
```
