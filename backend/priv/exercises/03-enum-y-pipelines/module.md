---
title: "Funciones anónimas, Enum y pipelines"
summary: "Funciones de primera clase (fn y &), Enum.map/filter/reduce y tuberías con |>."
readings:
  - title: "Apunte: Funciones anónimas, Enum y pipelines (BkJNWgLtGe)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/BkJNWgLtGe"
---
- **Funciones como valores:** se crean con `fn x -> x + 1 end` (admite varias cláusulas con pattern matching) o con captura `&(&1 + 1)` / `&String.trim/1`, y se invocan con punto: `f.(valor)`.
- **Tres pilares de `Enum`:** `Enum.map/2` transforma 1 a 1, `Enum.filter/2` selecciona los que dan truthy y `Enum.reduce(col, acc0, fn elem, acc -> nuevo_acc end)` pliega toda la colección en cualquier estructura.
- **Operaciones frecuentes sobre maps:** `Enum.find/2`, `Enum.group_by/2`, `Enum.sort_by/3`, `Enum.uniq_by/2` y `Enum.frequencies_by/2`.
- **Operador pipe `|>`:** pasa el resultado de la izquierda como **primer argumento** de la llamada a la derecha. Permite expresar transformaciones de datos como una línea de montaje legible.

```elixir
# fn multi-cláusula y captura &
format = fn
  {:ok, v} -> "OK:#{v}"
  {:error, _} -> "ERR"
end
Enum.map([{:ok, 1}, {:error, :timeout}], format)

# Pipeline sobre colección de maps
orders
|> Enum.filter(&(&1.status == :paid))
|> Enum.map(& &1.total)
|> Enum.reduce(0, &+/2)
```
