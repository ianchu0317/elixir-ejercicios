---
title: "Procesos con estado"
summary: "Separar dominio puro de servidor concurrente, carga con Stream y pruebas bajo contención."
readings:
  - title: "Apunte: Procesos con estado — Biblioteca (H1QIsCc2bg)"
    url: "https://hackmd.io/@7k6x0-lQSIe6vtz2KwjLAw/H1QIsCc2bg"
---
- **Arquitectura en dos capas:** mantené las reglas de negocio en un **módulo puro** (`Library.reserve(lib, isbn, user) -> {:ok, new_lib} | {:error, reason}`) y dejá en `LibraryServer` únicamente la recepción de mensajes, respuestas y paso de estado `loop(new_lib)`. Así testeás las reglas sin procesos y la concurrencia encima.
- **Streams para archivos:** `File.stream!(path)` + `Stream.drop(1)` + `Stream.map/2` procesa línea por línea sin cargar todo el archivo intermedio en listas hasta materializarlo con `Map.new/1`.
- **Error clásico de estado:** en la rama `{:ok, next_state}` hay que llamar `loop(next_state)`; si por distracción llamás `loop(state)`, la respuesta sale `:ok` pero el cambio desaparece en el siguiente mensaje.
- **Verificación bajo carrera:** si hay `K` ejemplares y compiten `N > K` clientes a la vez, deben observarse exactamente `K` éxitos, `N - K` rechazos y stock final `0`.

```elixir
# Dominio puro + loop delgado
case Library.reserve(lib, isbn, user) do
  {:ok, next_lib} ->
    send(caller, {ref, :ok})
    loop(next_lib)

  {:error, _} = err ->
    send(caller, {ref, err})
    loop(lib)
end
```
