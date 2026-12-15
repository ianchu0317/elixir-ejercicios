## ¿Por qué conviene separar `Library` (puro) de `LibraryServer` (proceso)?
Porque las reglas e invariantes de negocio se prueban rápido con datos de entrada/salida deterministas, y el proceso servidor queda reducido a unas pocas líneas fáciles de auditar (sin mezclar reglas complejas con `send`/`receive`).

## ¿Qué ventaja tiene `Stream.drop/2` + `Stream.map/2` frente a `Enum` al leer un CSV?
`Stream` compone las transformaciones perezosamente en una sola pasada línea por línea desde el archivo, sin construir una lista nueva en memoria por cada etapa intermedia.

## ¿Por qué 100 clientes pidiendo al mismo tiempo 10 libros no necesitan locks ni mutexes?
Porque todos envían mensajes a un único proceso dueño del estado (`LibraryServer`), que desencola y ejecuta una transición completa `lib -> next_lib` antes de leer el siguiente mensaje.
