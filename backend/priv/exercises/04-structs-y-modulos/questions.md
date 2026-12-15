## ¿Qué ventaja tiene `%{product | stock: n}` frente a `Map.put(product, :stok, n)`?
Con `%{product | stock: n}` el compilador o la VM verifican que la clave exista en el struct: un typo como `:stok` falla de inmediato con `KeyError` en lugar de agregar silenciosamente una clave basura.

## ¿Un patrón `%{id: id}` encaja con un struct `%Product{id: 1}`? ¿Y al revés?
Sí: todo struct es un map por debajo, así que `%{id: id}` encaja con `%Product{id: 1}`. Al revés no: `%Product{id: id}` exige que sea específicamente un `Product` y rechaza maps planos u otros structs.

## ¿Por qué los structs puros no alcanzan por sí solos para manejar stock concurrente?
Porque los valores son inmutables: si dos llamadas concurrentes reciben la misma copia `shop_v1` con `stock: 1`, ambas calculan un `shop_v2` válido con `stock: 0` sin enterarse de la otra. Se necesita un proceso que sea la única fuente de verdad y procese un pedido por vez.
