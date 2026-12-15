---
title: "Cargar catálogo CSV con File.stream! y Stream"
type: complete
order: 1
main_file: lib/book_loader.ex
---
## Enunciado

Completá `BookLoader.load_csv(path)`: lee un archivo CSV con encabezado `isbn,title,copies` y devuelve un map `%{isbn => %{title: title, copies: entero}}`.

Usá un pipeline perezoso con `File.stream!(path)` → `Stream.drop(1)` → `Stream.map(...)` → `Map.new()`. Ignorá saltos de línea finales con `String.trim/1`.

## Pista 1

Cada línea (después de `String.trim/1`) se separa con `String.split(line, ",")`, dando `[isbn, title, copies_str]`.

## Pista 2

Convertí `copies_str` con `String.to_integer/1` y devolvé `{isbn, %{title: title, copies: String.to_integer(copies_str)}}` para que `Map.new/1` construya el map directamente.
