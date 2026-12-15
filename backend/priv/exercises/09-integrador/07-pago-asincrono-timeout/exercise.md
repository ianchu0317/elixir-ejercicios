---
title: "Pago simulado en Task sin bloquear el GenServer, con timeout"
type: implement
order: 7
main_file: lib/checkout_gateway.ex
---
## Enunciado

Cobrar contra una pasarela de pagos tarda decenas o cientos de milisegundos (y puede colgarse). Si bloqueás el `GenServer` del evento esperando el pago, nadie más puede siquiera consultar disponibilidad.

Implementá `CheckoutGateway` (`GenServer`):
- `start_link(stock)`: arranca con `available: stock, sold: 0`.
- `available(srv)`: lectura instantánea de `available` (debe responder en `< 50 ms` incluso mientras haya pagos lentos en vuelo).
- `pay_and_buy(srv, qty, payment_fun, timeout_ms \\ 500)`:
  1. En el `GenServer`, verifica si `available >= qty`. Si no alcanza, responde inmediatamente `{:error, :insufficient}`.
  2. Si alcanza, **retiene** provisoriamente `qty` descontándolo de `available`, **no bloquea el `GenServer`** (`{:noreply, state}`) y lanza una `Task` / worker aislado con límite `timeout_ms` que ejecuta `payment_fun.()`:
     - Si `payment_fun.()` devuelve `{:ok, tx_id}` dentro del timeout → el `GenServer` suma `qty` a `sold` y responde `{:ok, tx_id}` al cliente con `GenServer.reply/2`.
     - Si `payment_fun.()` devuelve `{:error, reason}`, lanza excepción o **supera `timeout_ms`** (matando la tarea colgada) → el `GenServer` **restituye** `qty` a `available` y responde `{:error, :payment_rejected}` o `{:error, :payment_timeout}` según corresponda.

## Pista 1

En la `Task` coordinadora podés ejecutar la función de pago con `inner = Task.async(payment_fun)` y `Task.yield(inner, timeout_ms) || Task.shutdown(inner, :brutal_kill)` (dentro de `try/rescue` o `spawn_monitor`), enviando el veredicto `{:payment_finished, from, qty, outcome}` de vuelta al `GenServer`.

## Pista 2

Posibles `outcome` enviados al `GenServer`:
- `{:ok, tx_id}` → `sold: s.sold + qty`, `GenServer.reply(from, {:ok, tx_id})`
- `:timeout` → `available: s.available + qty`, `GenServer.reply(from, {:error, :payment_timeout})`
- `:rejected` → `available: s.available + qty`, `GenServer.reply(from, {:error, :payment_rejected})`
