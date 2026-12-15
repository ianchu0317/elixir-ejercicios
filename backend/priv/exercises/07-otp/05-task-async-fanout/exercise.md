---
title: "Task: paralelizar consultas independientes (fan-out)"
type: implement
order: 5
main_file: lib/price_aggregator.ex
---
## Enunciado

Implementá `PriceAggregator.best_quote(providers, timeout_ms \\ 500)`:
- `providers` es una lista de tuplas `{provider_name, fun}` donde `fun.()` devuelve un precio entero (pero puede tardar lento o superar `timeout_ms`).
- Ejecutá **todos los proveedores en paralelo** usando `Task` (por ejemplo `Task.async_stream/3` con `on_timeout: :kill_task`).
- Ignorá los proveedores cuya tarea haya expirado por timeout y devolvé `{:ok, {mejor_proveedor, menor_precio}}` entre los que respondieron a tiempo, o `{:error, :no_quotes}` si ninguno llegó a tiempo.

## Pista 1

`Task.async_stream(providers, fn {name, fun} -> {name, fun.()} end, timeout: timeout_ms, on_timeout: :kill_task)` corre todas las funciones a la vez y produce `{:ok, {name, price}}` o `{:exit, :timeout}` por cada una.

## Pista 2

Quedate con los elementos `{:ok, quote}` (p. ej. `for {:ok, q} <- stream, do: q`) y elegí el menor precio con `Enum.min_by(&elem(&1, 1))` si la lista no está vacía.
