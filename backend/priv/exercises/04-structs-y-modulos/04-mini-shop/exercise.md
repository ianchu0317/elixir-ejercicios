---
title: "Mini-proyecto Shop por etapas"
type: project
order: 4
main_file: lib/shop.ex
stages:
  - id: catalog
    title: "Etapa 1: Catálogo y productos"
    tests:
      - stage1_catalog_test.exs
  - id: cart
    title: "Etapa 2: Carrito y total"
    tests:
      - stage2_cart_test.exs
  - id: checkout
    title: "Etapa 3: Checkout todo-o-nada"
    tests:
      - stage3_checkout_test.exs
---
## Enunciado

Implementá el dominio puro de una tienda (`Product`, `Cart` y `Shop`) avanzando por sus **3 etapas** (cada etapa destraba los tests de la siguiente):

1. **Catálogo (`Product` y `Shop`):**
   - `%Product{id, name, price, stock}` y `%Shop{products: %{}, carts: %{}}`.
   - `Shop.new/0` devuelve `%Shop{}`.
   - `Shop.add_product(shop, %Product{} = p)` guarda el producto bajo su `p.id` y devuelve el `Shop` actualizado.
2. **Carritos (`Cart` y operaciones en `Shop`):**
   - `%Cart{user, items: %{}}` donde `items` mapea `product_id => cantidad`.
   - `Shop.new_cart(shop, user)` registra un `%Cart{user: user}` vacío bajo `shop.carts[user]`.
   - `Shop.add_to_cart(shop, user, product_id, qty)` (con `qty > 0`): si el producto existe en `shop.products`, suma `qty` en `cart.items[product_id]` y devuelve `{:ok, updated_shop}`; si no existe, devuelve `{:error, :unknown_product}`.
   - `Shop.cart_total(shop, user)` devuelve la suma `qty * price` de los ítems del carrito de `user`.
3. **Checkout atómico:**
   - `Shop.checkout(shop, user)`: verifica que **todos** los ítems del carrito tengan `stock >= qty`.
   - Si alcanza para todos, descuenta el stock de cada producto involucrado, vacía `items` del carrito de `user` (`%{}`) y devuelve `{:ok, total_cobrado, updated_shop}`.
   - Si **alguno** no tiene stock suficiente, devuelve `{:error, :insufficient_stock}` (sin modificar nada).

## Pista 1

Guardá `products` como `%{product_id => %Product{}}` y `carts` como `%{user => %Cart{}}`. En `add_to_cart/4` usá `Map.update(cart.items, product_id, qty, &(&1 + qty))`.

## Pista 2

En `checkout/2`, calculá primero `total = cart_total(shop, user)` y chequeá `Enum.all?(cart.items, fn {id, qty} -> shop.products[id].stock >= qty end)`.

## Pista 3

Si `Enum.all?/2` da `true`, recorré `cart.items` con `Enum.reduce(cart.items, shop.products, ...)` descontando `stock`, limpiá `%{cart | items: %{}}` y devolvé `{:ok, total, updated_shop}`.
