# PROGRESO — Estado actual y guía para retomar

Última actualización: **cierre de Fase 1** (esperando OK del usuario para iniciar Fase 2).

---

## Resumen de fases

| Fase | Alcance | Estado |
|---|---|---|
| **Fase 0** | Plan de arquitectura, decisiones de stack y ajustes acordados | **Completada** |
| **Fase 1** | Esqueleto vertical (Docker, backend, runner seguro, frontend, validador + 2 ejercicios) | **Completada** |
| **Fase 2** | Módulos 0 a 3 completos (`00-herramientas`, `01-fundamentos`, `02-recursion`, `03-enum-y-pipelines`) | **Pendiente (próxima)** |
| **Fase 3** | Módulos 4 a 6 completos (`04-structs-y-modulos`, `05-procesos`, `06-procesos-con-estado`) | Pendiente |
| **Fase 4** | Módulos 7 y 8 completos (`07-otp`, `08-websockets-cowboy`) | Pendiente |
| **Fase 5** | Módulo 9 integrador chico (`09-integrador`, sin armar el TP completo) | Pendiente |
| **Fase 6** | Pulido final (README, accesibilidad, tests extra del runner, `./scripts/ci.sh`) | Pendiente |

---

## Qué ya está implementado y verificado (Fases 0 y 1)

### 1. Decisiones cerradas con el usuario
- **Versión:** Elixir 1.18 / OTP 27 en contenedor oficial (`elixir:1.18-otp-27`).
- **Módulo 5:** el usuario entregó el archivo con las 10 demos de procesos de la cátedra; quedó guardado en `docs/referencias/demos_procesos.ex` para usarlo como base de los ejercicios del Módulo 5 en la Fase 3.
- **Módulo 9:** el usuario pidió explícitamente **no** armar el TP completo dentro de la app (el TP lo va a resolver aparte), sino una **mini-aplicación chica** que sirva para verificar que domina todos los temas vistos.

### 2. Sandbox y runner aislado (`sandbox/` y `backend/lib/dojo/runner/`)
- Proyecto Mix precompilado en `/opt/sandbox` con `jason`, `cowboy`, `gun`, `DojoRunner` (`Main`, `Formatter`, `IOCollector`, `Events`) y helpers `DojoTest.Predict`, `DojoTest.Concurrency` (`race/3` con barrera `:go`, `repeat/2`, `concurrently/3`) y `DojoTest.Net` (`free_port/0`).
- Ejecución en VM nueva por corrida con `setpriv` (`uid=sandbox`), sin permisos de lectura sobre `/data` ni `/opt/app` (verificado: `File.ls("/data")` y `File.ls("/opt/app")` devuelven `{:error, :eacces}`).
- Protección contra loop infinito en tests y en compilación, exceso de memoria (heap limit + watchdog de RSS en `/proc`), `System.halt/1` y errores de compilación.
- Traducción de errores de compilación y de ExUnit a mensajes claros en español en `backend/lib/dojo/runner/explain.ex`.
- Soporte en `Dojo.Runner` para todos los tipos de ejercicio: `predict`, `complete`, `implement`, `find_bug`, `project` (desbloqueo progresivo de `stages`) y `write_tests` (validación contra `solution/` + detección obligatoria de `bugs/*`).

### 3. Backend, persistencia y validación (`backend/`)
- Servidor Plug + Cowboy en `127.0.0.1:4000` sirviendo `/api/*` y el build estático del frontend.
- Persistencia SQLite (`exqlite` en modo WAL) en `/data/dojo.sqlite3` (volumen Docker `elixir_dojo_data`) con tablas `exercise_progress`, `attempts`, `question_reveals` y `schema_version`.
- `mix exercises.validate` implementado en `backend/lib/mix/tasks/exercises.validate.ex`: verifica estructura, 3 pistas, que el starter falle (y compile salvo `starter_compiles: false`), que la solución pase todas las etapas y que `write_tests` detecte todos los bugs.
- Suite `mix test` del backend (`backend/test/sandbox_safety_test.exs` y `backend/test/progress_api_test.exs`): **6 tests, 0 fallos**.

### 4. Frontend (`frontend/`)
- React 18 + Vite + TypeScript + CodeMirror 6 (`codemirror-lang-elixir` vía `StreamLanguage.define(elixir)`), `react-markdown` + `remark-gfm`.
- Barra lateral con progreso por módulo y global, toggle de modo oscuro/claro, exportar progreso JSON, importar JSON y borrar todo con confirmación.
- Página de módulo con link a lectura original, teoría colapsable, lista de ejercicios con tipo y estado, y preguntas de autoevaluación con respuesta oculta.
- Página de ejercicio con pestañas por archivo (incluyendo archivos `readonly`), autoguardado con debounce, atajo `Ctrl+Enter`/`Cmd+Enter`, botón de restaurar código inicial, pistas progresivas (3 niveles), solución bloqueada hasta 3 intentos fallidos o confirmación explícita, stepper de etapas para `project`, reporte de bugs cazados para `write_tests`, salida de `IO.puts`/`IO.inspect` por test e historial de intentos.

### 5. Ejercicios actuales (validados con `mix exercises.validate`: 2/2 OK)
1. `01-fundamentos/01-mesa-de-ordenes` (`implement`) — pattern matching en cabezas de función, tuplas, maps, listas y guards. *(Conservar su ID al completar el Módulo 1 en Fase 2).*
2. `05-procesos/06-dispensador-de-cupos` (`implement`) — servidor de stock concurrente a mano con `spawn`/`send`/`receive`, referencias únicas y tests de carrera con 80 procesos. *(Numerado `06-` a propósito para intercalar `01..05` y `07..` en Fase 3 sin romper progreso guardado).*

---

## Verificaciones ya corridas

- `docker compose build` → OK.
- `docker compose run --rm app mix exercises.validate` → `2/2 ejercicios OK (1 s)`.
- `mix test` en `backend/` → `6 tests, 0 failures` (timeout runtime, timeout compile-time, límite de memoria, `System.halt`, error de compilación localizado y flujo completo de API + export/import).
- `docker compose up -d` → verificado puerto `127.0.0.1:4000`, aislamiento `:eacces` del usuario `sandbox`, corrida de solución concurrente y persistencia del volumen `elixir_dojo_data` tras `docker compose down && docker compose up -d`.

---

## Cómo retomar en la próxima sesión

1. Leer `PLAN.md` y este `PROGRESO.md`.
2. Confirmar con el usuario si dio el OK de la Fase 1 o si pidió algún ajuste de UI/comportamiento.
3. Iniciar **Fase 2 — Módulos 0 a 3 completos**:
   - **`00-herramientas`**: `module.md`, `questions.md` y pocos ejercicios introductorios para aprender a leer fallos de ExUnit (`assert`, `refute`, `assert_receive`, `describe`/`test`, `setup`) y experimentar con `IO.inspect`.
   - **`01-fundamentos`**: completar todos los temas del apunte `HkVm6IOjWl` (tuplas, listas `[h | t]`, maps, keyword lists, `=` como match, rebinding, pin `^`, `_`, matching anidado, cabezas de función + guards —integrando `01-mesa-de-ordenes` ya creado—, inmutabilidad, `case`, `cond`, `if`), combinando tipos `predict`, `complete`, `find_bug` e `implement`.
   - **`02-recursion`**: caso base y recursivo (`sum`, `length`, `reverse`, `map`, `filter`, `count_even`, `sum_pairs`, `count_adults`), tail recursion con acumulador, reescrituras tail recursive, Fibonacci ingenuo vs. tail recursive y ejercicio `predict` de evaluación paso a paso.
   - **`03-enum-y-pipelines`**: apunte `BkJNWgLtGe` (`fn` y `&`, funciones como argumentos, `Enum.map/filter/reduce`, implementar `map` y `filter` con `reduce`, operador `|>`, orden de transformaciones, colecciones de maps de usuarios/productos/órdenes/vuelos y ejercicios integradores de pipeline).
4. Al cerrar la Fase 2, reconstruir y correr `docker compose run --rm app mix exercises.validate` (debe dar 100 % OK), actualizar `PROGRESO.md` y **detenerse** esperando el OK antes de pasar a la Fase 3.
