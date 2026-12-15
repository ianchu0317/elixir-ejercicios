---
title: "Mesa de órdenes: matching en cabezas de función"
type: implement
order: 7
main_file: lib/order_desk.ex
timeout_ms: 10000
---
## Enunciado

Trabajás en la mesa de ayuda de una tienda online. Implementá el módulo `OrderDesk` usando
**pattern matching en la cabeza de las funciones** y **guards**. No uses `if` ni `case`:
la idea es que cada caso sea una cláusula distinta.

### `describe_result/1`

Recibe el resultado de procesar una orden y devuelve un texto:

| Entrada | Salida |
|---|---|
| `{:ok, total}` con `total > 0` | `"Orden aprobada por $<total>"` |
| `{:ok, 0}` | `"Orden gratuita"` |
| `{:error, :no_stock}` | `"Sin stock"` |
| `{:error, motivo}` (cualquier otro átomo) | `"Error: <motivo>"` |

### `shipping_cost/1`

Recibe un map con `:country` y `:weight` (kg). Solo se envía a Argentina (`"AR"`):

- `weight <= 1` → `500`
- `weight <= 5` → `1200`
- más pesado → `3000`
- cualquier otro país → `:not_available`

El map puede tener **otras claves** además de esas dos.

### `first_two_items/1`

Recibe un map con `:items` (una lista) y devuelve:

- `{primero, segundo}` si hay al menos dos ítems,
- `{primero, nil}` si hay exactamente uno,
- `:empty` si la lista está vacía.

> Tip: corré los tests seguido. Cada test que pasa te dice que una cláusula está bien.

## Pista 1

Pensá cada fila de la tabla como **una cláusula** de la función. Elixir prueba las cláusulas
en orden, de arriba hacia abajo: ¿qué pasa si ponés la cláusula general `{:error, motivo}`
antes que `{:error, :no_stock}`?

## Pista 2

- Los guards van después del patrón: `def f({:ok, total}) when total > 0`.
- Para los maps, el patrón `%{country: "AR", weight: w}` encaja aunque el map tenga más claves.
- Para las listas: `[a, b | _]` encaja con dos o más elementos y `[a]` con exactamente uno.
- Para interpolar un átomo en un string alcanza con `"Error: #{motivo}"`.

## Pista 3

```elixir
def describe_result({:ok, 0}), do: "Orden gratuita"
def describe_result({:ok, total}) when total > 0, do: "Orden aprobada por $#{total}"
def describe_result({:error, :no_stock}), do: ...
def describe_result({:error, reason}), do: ...

def shipping_cost(%{country: "AR", weight: w}) when w <= 1, do: 500
# ... dos cláusulas más para AR ...
def shipping_cost(%{}), do: :not_available

def first_two_items(%{items: [first, second | _]}), do: ...
def first_two_items(%{items: [only]}), do: ...
def first_two_items(%{items: []}), do: ...
```
