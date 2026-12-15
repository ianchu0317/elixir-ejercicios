---
title: "Mini-proyecto Biblioteca concurrente (100 clientes / 10 libros)"
type: project
order: 4
main_file: lib/library_server.ex
stages:
  - id: domain
    title: "Etapa 1: Dominio puro Library"
    tests:
      - stage1_domain_test.exs
  - id: server
    title: "Etapa 2: Proceso LibraryServer"
    tests:
      - stage2_server_test.exs
  - id: race
    title: "Etapa 3: 100 clientes compitiendo por 10 ejemplares"
    tests:
      - stage3_race_test.exs
---
## Enunciado

Implementá el caso completo del apunte (`Library` pura + `LibraryServer` con `spawn`/`send`/`receive`):

1. **Dominio puro (`lib/library.ex`):**
   - `Library.new(books_map)`: recibe `%{isbn => copias_enteras}` y arma `%Library{books: books_map, loans: MapSet.new()}` (donde `loans` guarda pares `{user, isbn}`).
   - `Library.available(lib, isbn)`: devuelve las copias actuales o `0` si el ISBN no existe.
   - `Library.reserve(lib, isbn, user)`:
     - si el ISBN no existe → `{:error, :unknown_book}`
     - si `{user, isbn}` ya está en `loans` → `{:error, :already_borrowed}`
     - si las copias son `0` → `{:error, :no_copies}`
     - si hay copias → descuenta 1 copia, agrega `{user, isbn}` a `loans` y devuelve `{:ok, updated_lib}`.
   - `Library.return_book(lib, isbn, user)`:
     - si `{user, isbn}` está en `loans`, lo quita, suma 1 copia y devuelve `{:ok, updated_lib}`;
     - si no lo tenía prestado → `{:error, :not_borrowed}`.
2. **Proceso servidor (`lib/library_server.ex`):**
   - `LibraryServer.start(books_map)` inicia el proceso con `Library.new(books_map)`.
   - `LibraryServer.reserve(server, isbn, user)` devuelve `:ok` o `{:error, reason}`.
   - `LibraryServer.return_book(server, isbn, user)` devuelve `:ok` o `{:error, reason}`.
   - `LibraryServer.available(server, isbn)` devuelve el entero de copias disponibles.
3. **Contención real:**
   - La etapa 3 lanza **100 clientes concurrentes** contra un libro con **10 ejemplares** y verifica que haya exactamente **10 `:ok`**, **90 `{:error, :no_copies}`** y `0` copias restantes.

## Pista 1

Resolvé y probá primero `Library` sin pensar en procesos: `MapSet.member?(lib.loans, {user, isbn})`, `MapSet.put/2` y `MapSet.delete/2` hacen muy simple evitar préstamos duplicados.

## Pista 2

En `LibraryServer`, concentrá la comunicación sincrónica en un helper `call(server, msg)` con `ref = make_ref()` y `{^ref, reply}`.

## Pista 3

En `loop(lib)`, cuando `Library.reserve(lib, isbn, user)` devuelve `{:ok, next_lib}`, respondé `:ok` al cliente y llamá `loop(next_lib)`; cuando devuelve `{:error, _} = err`, respondé `err` y llamá `loop(lib)`.
