---
title: "Structs y diseño de módulos"
summary: "Modelado de dominio con defstruct, invariantes puros y actualización inmutable jerárquica."
readings:
  - title: "Apunte: Structs, módulos y procesos (rkFpXqZhbl)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/rkFpXqZhbl"
---
- **Structs (`defstruct`):** son maps con conjunto fijo de campos en compilación y etiqueta de tipo (`__struct__`). `@enforce_keys [:id]` obliga a pasar claves críticas al construir `%Product{...}`.
- **Matching y actualización:** `def ship(%Order{} = o)` acepta solo structs `Order` (no cualquier map). `%{o | status: :sent}` valida en compilación que `:status` exista en `Order`.
- **Ojo con `Access`:** los structs **no** implementan `struct[:campo]` ni `put_in(s[:campo], v)` por defecto; actualizalos con `%{s | campo: v}` o `Map.update!/3`.
- **Límite del modelo puramente funcional:** una función pura `Shop.checkout(shop, cart)` devuelve un nuevo `%Shop{}`, pero si dos clientes parten de la misma referencia vieja de `shop`, ninguno ve el descuento del otro (*lost update*). Para coordinar estado vivo hará falta un proceso.

```elixir
defmodule Product do
  @enforce_keys [:id, :price]
  defstruct [:id, :price, stock: 0]
end

p = %Product{id: :mate, price: 4500, stock: 5}
p2 = %{p | stock: p.stock - 1}

# Actualizar un struct guardado dentro de un map de productos:
products = %{mate: p}
updated_products = Map.update!(products, :mate, fn prod -> %{prod | stock: prod.stock - 1} end)
```
