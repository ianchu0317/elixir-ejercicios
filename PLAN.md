# PLAN — Elixir Dojo (Plataforma local de práctica de Elixir y OTP)

Documento de referencia de arquitectura, decisiones y hoja de ruta del proyecto para mantener contexto entre sesiones.

---

## 1. Objetivo y reglas del proyecto

- **Meta pedagógica:** aprender Elixir y OTP resolviendo ejercicios prácticos locales (con foco en concurrencia, procesos, OTP y WebSockets con Cowboy) para llegar preparado a encarar por cuenta propia el TP final de la materia (Ticketera Virtual), **sin que la plataforma regale la solución ni arme el TP completo**.
- **Reglas de trabajo:**
  - Avance por **módulos individuales** en el orden: `01`, `02`, `03`, `00`, `04`, `05`, `06`, `07`, `08`, `09`. Al cerrar cada módulo se valida (`mix exercises.validate --only <modulo>`), se actualiza `PROGRESO.md`, se avisa que ya está listo para usar y se continúa con el siguiente sin esperar OK salvo pedido de cambios.
  - **Idioma:** interfaz, teoría, enunciados, pistas, explicaciones de errores y preguntas en **español (Argentina)**. Código, módulos e identificadores en **inglés**.
  - **Teoría mínima:** `module.md` de ~1 pantalla (15 a 30 líneas) con conceptos clave en viñetas, 3 a 5 ejemplos cortos y link a la lectura original. El grueso son muchos ejercicios cortos (2 a 10 min, una idea por ejercicio).
  - **100 % local y offline:** sin servicios externos ni IA en tiempo de ejecución; un único `docker compose up --build` levanta todo en `http://localhost:4000` (publicado únicamente en `127.0.0.1`).

---

## 2. Arquitectura y stack elegido

```mermaid
flowchart LR
  UI["Frontend: React 18 + Vite + TS + CodeMirror 6"] -- "HTTP JSON (/api/*)" --> API["Backend: Plug + Cowboy (:4000)"]
  API --> CAT["Dojo.Catalog (:persistent_term)"]
  API --> DB["Dojo.Store: SQLite (exqlite, WAL) en /data"]
  API --> POOL["Dojo.Runner.Pool (cola con límite concurrente)"]
  POOL -- "Port + setpriv (uid sandbox) + timeout" --> VM["VM Elixir nueva en /tmp/dojo-runs/run-xxxx"]
  VM -- "-pa /opt/sandbox/_build/prod/lib/*/ebin" --> DEPS["Sandbox precompilado: cowboy, jason, gun, ExUnit, DojoRunner, DojoTest"]
  VM -- "events.jsonl + IO capturado por test" --> POOL
```

| Componente | Elección | Justificación |
|---|---|---|
| Elixir / OTP | `elixir:1.18-otp-27` | Cumple 1.17+, estable, incluye herramientas de sistema (`setpriv`, `timeout`). |
| Servidor HTTP | `plug_cowboy` + `jason` | Sin Phoenix (pedido explícito); mismo ecosistema HTTP/WS que usa la materia. |
| Persistencia | **SQLite con `exqlite` directo** (sin Ecto) | Escrituras atómicas con WAL para autoguardado frecuente, consultas simples sobre historial de intentos y backup en un único archivo (`/data/dojo.sqlite3` en volumen nombrado `elixir_dojo_data`). |
| Catálogo | Archivos en `backend/priv/exercises/` + `yaml_elixir` | Agregar un ejercicio es solo crear una carpeta sin tocar código de la app. |
| Frontend | React 18 + Vite + TypeScript + CodeMirror 6 (`codemirror-lang-elixir`) + `react-markdown` (`remark-gfm`) | Compilado estático en multi-stage build y servido por `Plug.Static` (sin Node en runtime). Modo oscuro/claro persistido en `localStorage`. |

---

## 3. Estructura del repositorio

```text
.
├── PLAN.md                       # Este documento (arquitectura y hoja de ruta)
├── PROGRESO.md                   # Estado actual por fase y guía para retomar
├── README.md                     # Uso, backup/reset y creación de ejercicios
├── Dockerfile                    # Multi-stage: node build -> elixir build -> runtime offline
├── docker-compose.yml            # 127.0.0.1:4000, volumen elixir_dojo_data, límites y capabilities
├── scripts/ci.sh                 # Build + mix exercises.validate + mix test
├── docs/referencias/
│   └── demos_procesos.ex         # Demos originales de cátedra/Slack para el Módulo 5
├── sandbox/                      # Proyecto Mix precompilado contra el que corre el código del alumno
│   ├── mix.exs                   # jason, cowboy, gun
│   ├── runner/run.exs            # Entrypoint de cada ejecución aislada
│   └── lib/
│       ├── dojo_runner/          # Main, Formatter (ExUnit -> JSONL), IOCollector, Events
│       └── dojo_test/            # Helpers para ejercicios: DojoTest.Predict, DojoTest.Concurrency, DojoTest.Net
├── backend/                      # Aplicación Mix :dojo
│   ├── mix.exs                   # plug_cowboy, jason, exqlite, yaml_elixir
│   ├── lib/dojo/
│   │   ├── application.ex        # Árbol de supervisión
│   │   ├── config.ex             # Variables DOJO_*
│   │   ├── catalog.ex            # Carga en :persistent_term
│   │   ├── catalog/              # Parser de frontmatter/pistas/preguntas y structs
│   │   ├── store.ex              # GenServer SQLite + migraciones con schema_version
│   │   ├── progress.ex           # Reglas de negocio (bloqueo de solución, pistas, export/import)
│   │   ├── runner.ex             # Orquestación por tipo (standard, project por etapas, write_tests)
│   │   ├── runner/               # Pool, Sandbox, Result, Explain (errores en español)
│   │   ├── api.ex                # Endpoints JSON (/api/*)
│   │   └── router.ex             # Plug.Static + /api + SPA fallback
│   ├── lib/mix/tasks/
│   │   └── exercises.validate.ex # Puerta de calidad: mix exercises.validate
│   ├── priv/exercises/           # Contenido de módulos y ejercicios
│   └── test/                     # Tests del runner aislado y de la API/persistencia
└── frontend/                     # SPA React + TypeScript + CodeMirror 6
    └── src/
        ├── api.ts, types.ts, labels.ts, styles.css
        ├── components/           # Sidebar, CodeEditor, Markdown
        └── pages/                # ModulePage, ExercisePage
```

---

## 4. Formato de módulos y ejercicios

```text
backend/priv/exercises/
  <NN-modulo>/
    module.md                     # Frontmatter (title, summary, readings) + teoría breve
    questions.md                  # Preguntas de comprensión (## Pregunta \n Respuesta)
    <NN-slug>/
      exercise.md                 # Frontmatter + enunciado + ## Pista 1 / ## Pista 2 / ## Pista 3
      starter/                    # Archivos iniciales visibles (1 pestaña por archivo)
      tests/                      # Suite ExUnit (oculta salvo show_tests: true)
      solution/                   # Solución de referencia
      bugs/<id-bug>/              # Solo para type: write_tests (implementaciones con bugs)
```

### Tipos de ejercicio soportados por el runner
1. `predict`: código en `readonly` + archivo editable `prediccion.txt` validado con `DojoTest.Predict.assert_prediction/2`.
2. `complete`: completar partes faltantes del starter hasta pasar ExUnit.
3. `implement`: implementar funciones/módulos a partir de su especificación.
4. `find_bug`: código que parece razonable pero falla algún caso funcional o de concurrencia.
5. `project`: varios módulos y tests agrupados en `stages` dentro del frontmatter; la etapa `N+1` se desbloquea recién al pasar la etapa `N`.
6. `write_tests`: el alumno edita `test/*_test.exs`; el runner valida que pasen contra `solution/` y que fallen contra **todas** las variantes en `bugs/*`.

### Regla de bloqueo de solución
La solución de referencia **no viaja** en `GET /api/exercises/:mod/:slug` mientras no haya sido vista. Se habilita recién tras **3 intentos fallidos** o con confirmación explícita (`{"confirm": true}`), y queda registrado `solution_viewed_at`.

---

## 5. Estrategia de sandbox y seguridad local

- Cada ejecución crea un directorio temporal `/tmp/dojo-runs/run-<id>` (`0700` perteneciente a `sandbox:sandbox`) y levanta una **VM de Elixir nueva** mediante `setpriv --reuid=sandbox --regid=sandbox --clear-groups --no-new-privs`.
- `/data` y `/opt/app` tienen permisos `0700` de `root`, por lo que el código del alumno recibe `:eacces` si intenta leer la base SQLite, los tests ocultos o las soluciones de otros ejercicios.
- **Corte garantizado:**
  - Timeout por test en ExUnit (`timeout_ms`, por defecto 10 s) + `timeout -s KILL` del SO + timer duro en `Dojo.Runner.Sandbox` que envía `kill -KILL -<pgid>` a todo el grupo de procesos.
  - Límite de heap por proceso Erlang (`:max_heap_size` con `kill: true`) + watchdog en la plataforma que mide el RSS del grupo de procesos en `/proc` cada 100 ms y mata el grupo si supera `memory_mb`.
  - Contenedor con `cap_drop: [ALL]` (solo `SETUID`, `SETGID`, `CHOWN`, `DAC_OVERRIDE`, `FOWNER`, `KILL`), `no-new-privileges`, `mem_limit: 1536m` y `pids_limit: 512`.

---

## 6. Contenido por módulo y decisiones acordadas

- **Módulo 0 — Herramientas (`00-herramientas`):** `iex`, `mix new`, `recompile()`, cómo leer tests de ExUnit (`assert`, `refute`, `assert_receive`, `describe`/`test`, `setup`).
- **Módulo 1 — Fundamentos (`01-fundamentos`):** lectura `HkVm6IOjWl`. Tuplas, listas `[h | t]`, maps, keyword lists, `=` como match, rebinding, pin `^`, `_`, matching anidado y en cabezas de función, guards, inmutabilidad, `case`, `cond`, `if`.
- **Módulo 2 — Recursión (`02-recursion`):** lectura `HkVm6IOjWl`. Caso base y recursivo (`sum`, `length`, `reverse`, `map`, `filter`, `count_even`, `sum_pairs`, `count_adults`), tail recursion con acumulador, reescrituras tail recursive, Fibonacci ingenuo vs. tail recursive, predicción paso a paso.
- **Módulo 3 — Funciones anónimas, Enum y pipelines (`03-enum-y-pipelines`):** lectura `BkJNWgLtGe`. `fn` y `&`, funciones como argumentos, `Enum.map/filter/reduce`, `map` y `filter` con `reduce`, `|>`, orden de transformaciones, colecciones de maps e integradores.
- **Módulo 4 — Structs y módulos (`04-structs-y-modulos`):** lectura `rkFpXqZhbl`. Mini-proyecto `Shop` por etapas (`Product`, `Cart`, `Shop`: `new`, `add_product`, `new_cart`, `add_to_cart`, `cart_total`, `checkout`), actualización inmutable jerárquica y ejercicio final que evidencia la condición de carrera conceptual sobre estado compartido viejo.
- **Módulo 5 — Procesos (`05-procesos`):** lectura `rkFpXqZhbl` + demos de cátedra guardadas en `docs/referencias/demos_procesos.ex` (`SpawnDemo`, `MailboxDemo`, `PingServer`, `RegisteredEcho`, `MonitorNormalDemo`, `MonitorCrashDemo`, `TaskLikeDemo`, `BottleneckDemo`, `DelegationDemo`, `RegisterAndMonitorManyDemo`) + `Process.link` / `trap_exit` y `ShopServer` a mano.
- **Módulo 6 — Procesos con estado (`06-procesos-con-estado`):** lectura `H1QIsCc2bg`. Mini-proyecto biblioteca (`Book`, `User`, carga de CSV con `File.stream!`/`Stream.drop`/`Map.new`, `Library.reserve`, `LibraryServer` a mano, clientes concurrentes, `collect_results`, 100 clientes / 10 libros = 10 éxitos y 90 rechazos, y ejercicio `find_bug` de `loop(library)` vs `loop(new_library)`).
- **Módulo 7 — OTP (`07-otp`):** lectura `ByWloXU1Xe`. `GenServer` (`init`, `handle_call`, `handle_cast`, `handle_info`), API cliente vs callbacks, `call` vs `cast`, `CounterServer` con `decrement` y `reset`, `Application` y `Supervisor` (`one_for_one`, crash/reinicio con cambio de PID y pérdida de estado), `Agent`, `Task` (`async/await`, no bloquear un GenServer con trabajo lento), `Registry`, `DynamicSupervisor`.
- **Módulo 8 — WebSockets con Cowboy (`08-websockets-cowboy`):** lectura `DtdHJ6B6TtmPcTuKfdp6Ag` (corrigiendo sintaxis de átomos a Elixir válido: `{:ok, state}`, `:text`, `:flight_updated`). Router, `:cowboy.start_clear`, callbacks de `:cowboy_websocket`, un proceso por conexión, protocolo JSON `{"type", "payload"}`, suscripción y broadcast desde GenServer + `Registry`, testeado con cliente WebSocket real (`:gun`) en puerto libre (`DojoTest.Net.free_port/0`).
- **Módulo 9 — Piezas puntuales para el TP (`09-integrador`, mín. 12 ejercicios):** *(NO es un mini-TP ni proyecto acumulativo; el TP se resuelve aparte).* 12 ejercicios independientes (5 a 15 min) que practican las piezas necesarias: (1) invariante puro `capacidad = disponibles + reservadas + vendidas` con `find_bug`, (2) reserva con rechazo total sin tocar estado, (3) cola FIFO con `:queue` + `MapSet` sin duplicados, (4) `GenServer` con tuplas de error bajo concurrencia (`Task.async_stream`), (5) expiración con `Process.send_after` + `handle_info`, (6) `Process.monitor` y liberación en `{:DOWN, ...}`, (7) `Registry` por clave con desregistro automático, (8) `DynamicSupervisor` con crash aislado y reinicio, (9) `Task` para pago simulado sin bloquear el `GenServer` y con timeout, (10) idempotencia al confirmar reserva dos veces, (11) persistencia mínima en disco (`term_to_binary` / `:dets`) tras reinicio, (12) WebSocket mínimo con Cowboy (JSON `{"type","payload"}` + broadcast `websocket_info` testeado con `:gun`).

---

## 7. Hoja de ruta por módulos (cantidades máximas)

- [x] **Base (Fases 0 y 1):** Docker Compose, backend, frontend, persistencia SQLite, runner aislado, `mix exercises.validate` y `mix exercises.new`.
- [x] **1. `01-fundamentos`:** 8 / 8 ejercicios cortos (conservando `01-mesa-de-ordenes`).
- [x] **2. `02-recursion`:** 6 / 6 ejercicios cortos.
- [x] **3. `03-enum-y-pipelines`:** 8 / 8 ejercicios cortos.
- [x] **4. `00-herramientas`:** 3 / 3 ejercicios cortos.
- [x] **5. `04-structs-y-modulos`:** 5 / 5 ejercicios (incluye mini-proyecto `project`).
- [x] **6. `05-procesos`:** 8 / 8 ejercicios (basados en `docs/referencias/demos_procesos.ex`, conservando `06-dispensador-de-cupos`).
- [x] **7. `06-procesos-con-estado`:** 5 / 5 ejercicios (incluye mini-proyecto `project`).
- [x] **8. `07-otp`:** 10 / 10 ejercicios.
- [x] **9. `08-websockets-cowboy`:** 6 / 6 ejercicios.
- [x] **10. `09-integrador`:** 10 / 10 ejercicios independientes orientados a piezas del TP.
