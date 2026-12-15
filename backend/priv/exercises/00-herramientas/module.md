---
title: "Herramientas: IEx, Mix y ExUnit"
summary: "Flujo de trabajo local, depuración con IO.inspect y cómo leer suites de ExUnit."
readings:
  - title: "Documentación oficial: ExUnit.Assertions"
    url: "https://hexdocs.pm/ex_unit/ExUnit.Assertions.html"
---
- **Comandos cotidianos:** `mix new mi_app` crea un proyecto (`mix new mi_app --sup` con árbol OTP), `iex -S mix` abre la consola interactiva con tu proyecto cargado (`recompile()` recarga cambios sin salir) y `mix test` corre toda la suite (`mix test test/foo_test.exs:18` corre un solo test).
- **Depurar sin romper código:** `IO.inspect(valor, label: "paso")` imprime el valor y **devuelve ese mismo valor**, por lo que podés intercalarlo en medio de cualquier pipeline `|>`.
- **Cómo leer ExUnit:** `describe` agrupa casos, `setup` prepara datos frescos antes de cada `test` (inyectados como map en `test "...", %{...}`), `assert` exige truthy / match, `refute` exige falsy y `assert_receive patron, timeout_ms` espera un mensaje en el buzón del proceso de test.

```elixir
# IO.inspect en medio de un pipeline
[1, 2, 3]
|> Enum.map(&(&1 * 10))
|> IO.inspect(label: "multiplicados")
|> Enum.sum()

# Anatomía mínima de un test ExUnit
setup do
  {:ok, base: %{count: 0}}
end

test "incrementa y notifica", %{base: base} do
  assert base.count == 0
  send(self(), {:updated, 1})
  assert_receive {:updated, 1}, 100
end
```
