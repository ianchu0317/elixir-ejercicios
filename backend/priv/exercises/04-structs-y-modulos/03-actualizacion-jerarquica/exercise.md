---
title: "Bug clásico: Access y actualización de structs anidados"
type: find_bug
order: 3
main_file: lib/venue_roster.ex
---
## Enunciado

`VenueRoster` modela una sala (`%VenueRoster{sections: %{"platea" => %Section{free: 50}, ...}}`).
`occupy(venue, section_name, qty)` debería restar `qty` de `:free` en esa sección y devolver el `%VenueRoster{}` actualizado.

El código actual falla en ejecución porque intenta usar `put_in(venue[:sections][section_name][:free], ...)` como si los structs implementaran el comportamiento `Access` (`struct[:clave]`). Corregilo.

## Pista 1

Los maps comunes sí aceptan `Map.fetch/2` y `Map.put/3`, pero los structs no implementan `Access` por defecto: leé sus campos con `venue.sections` y actualizalos con `%{struct | campo: nuevo}`.

## Pista 2

Buscá la sección con `section = Map.fetch!(venue.sections, section_name)`, creá `updated_section = %{section | free: section.free - qty}` y devolvé `%{venue | sections: Map.put(venue.sections, section_name, updated_section)}`.
