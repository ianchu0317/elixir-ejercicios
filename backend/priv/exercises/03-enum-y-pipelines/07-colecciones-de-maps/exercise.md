---
title: "Agrupación y ordenamiento sobre vuelos"
type: implement
order: 7
main_file: lib/flight_board.ex
---
## Enunciado

Dada una lista de vuelos `%{code: "AR1200", origin: "AEP", dest: "BRC", price: 95000}`, implementá en `FlightBoard`:

- `codes_by_dest(flights)`: devuelve un map `%{destino => [códigos_ordenados_por_precio_asc]}`.
- `cheapest_from(flights, origin)`: devuelve el vuelo (map completo) más barato que sale de `origin`, o `nil` si no hay ninguno.

## Pista 1

Usá `Enum.group_by(flights, & &1.dest)` y luego transformá cada grupo con `Map.new/2` ordenando por `& &1.price` con `Enum.sort_by/2` y extrayendo `& &1.code`.

## Pista 2

Para `cheapest_from/2`: filtrá por `origin` y usá `Enum.min_by(& &1.price, fn -> nil end)`.
