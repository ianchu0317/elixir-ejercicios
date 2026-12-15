---
title: "Enum.filter y Enum.map sobre catálogo"
type: complete
order: 3
main_file: lib/catalog_view.ex
---
## Enunciado

Completá `CatalogView.available_labels/1`: recibe una lista de maps `%{name: nombre, price: precio, stock: stock}`, se queda solo con los productos que tienen `stock > 0` y devuelve una lista de strings con formato `"<name> ($<price>)"`, manteniendo el orden.

## Pista 1

Primero filtrá con `Enum.filter/2` según `p.stock > 0` y luego proyectá cada map a string con `Enum.map/2`.

## Pista 2

Con interpolación: `Enum.map(fn p -> "#{p.name} ($#{p.price})" end)`.
