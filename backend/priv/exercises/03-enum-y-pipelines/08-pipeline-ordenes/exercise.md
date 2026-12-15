---
title: "Pipeline integrador: ranking de clientes"
type: implement
order: 8
main_file: lib/sales_pipeline.ex
---
## Enunciado

Implementá `SalesPipeline.top_buyers(orders, limit)` encadenando un pipeline claro.

Cada orden tiene la forma `%{user: "ana", status: :paid | :cancelled | :pending, items: [%{qty: 2, unit_price: 500}, ...]}`.

Debe:
1. Quedarse únicamente con las órdenes con `status: :paid`.
2. Calcular el gasto total acumulado por cada `user` (sumando `qty * unit_price` de todos sus ítems).
3. Devolver los primeros `limit` compradores como lista de tuplas `{user, total_gastado}` ordenada de **mayor a menor** gasto (y ante empate, por `user` alfabético ascendente).

## Pista 1

Descomponé con una función privada `order_total(items)` para que el pipeline principal se lea de corrido: filtrar `:paid` → reducir o agrupar por `user` → ordenar → `Enum.take(limit)`.

## Pista 2

Para desempatar mayor gasto primero y nombre ascendente después en `Enum.sort_by/2`, podés usar la clave `fn {user, total} -> {-total, user} end`.
