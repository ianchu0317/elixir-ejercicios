# PLAN — Elixir Dojo (Plataforma local de práctica de Elixir y OTP)

Documento de referencia de arquitectura, decisiones y hoja de ruta del proyecto para mantener contexto entre sesiones.

---

## 1. Objetivo y reglas del proyecto

- **Meta pedagógica:** aprender Elixir y OTP resolviendo ejercicios prácticos locales (con foco en concurrencia, procesos, OTP y WebSockets con Cowboy) para llegar preparado a encarar por cuenta propia el TP final de la materia (Ticketera Virtual), **sin que la plataforma regale la solución ni arme el TP completo**.
- **Reglas de trabajo:**
  - Avance por **fases** (`Fase 0` a `Fase 6`). Al terminar cada fase: detenerse, mostrar cómo ejecutarla y verificarla, y esperar confirmación antes de avanzar.
  - **Idioma:** interfaz, teoría, enunciados, pistas, explicaciones de errores y preguntas en **español (Argentina)**. Código, módulos e identificadores en **inglés**.
  - **Teoría mínima:** resumen de 1 a 2 pantallas por módulo con link a la lectura original. El grueso es práctica.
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
- **Módulo 9 — Mini-aplicación integradora (`09-integrador`):** *(Acordado con el usuario: NO armar el TP completo acá; el TP se hace aparte).* Pequeña aplicación acotada (ej. boletería mínima de un recital/sala) que integra en pocos ejercicios cortos todos los bloques clave para verificar dominio antes del TP: invariante puro de stock, `GenServer` con expiración (`Process.send_after`), cola FIFO simple, `Registry` + `DynamicSupervisor`, persistencia básica, notificación por WebSocket, un ejercicio `write_tests` cazando bugs clásicos (sobreventa, reserva que no vence, doble confirmación) y checklist de autodiagnóstico de temas.

---

## 7. Fases del proyecto

- [x] **Fase 0 — Plan:** arquitectura, decisiones de stack, modelo de datos, formato de ejercicios y estrategia de sandbox.
- [x] **Fase 1 — Esqueleto vertical:** Docker Compose, backend completo, frontend completo, persistencia SQLite, runner aislado, `mix exercises.validate`, tests de seguridad del runner y 2 ejercicios completos de punta a punta.
- [ ] **Fase 2 — Módulos 0 a 3 completos:** teoría breve, preguntas, ejercicios de todos los tipos aplicables, pistas y `mix exercises.validate` al 100 %.
- [ ] **Fase 3 — Módulos 4 a 6 completos:** mini-proyecto `Shop`, ejercicios de procesos basados en `docs/referencias/demos_procesos.ex` y mini-proyecto `Library` con CSV y concurrencia.
- [ ] **Fase 4 — Módulos 7 y 8 completos:** OTP completo y WebSockets con Cowboy probados con cliente WS real.
- [ ] **Fase 5 — Módulo 9 integrador:** mini-aplicación chica de verificación de todos los temas + ejercicio `write_tests` + checklist de preparación para el TP.
- [ ] **Fase 6 — Pulido final:** revisión de README, UX/accesibilidad, manejo de errores borde, tests adicionales del runner (todos los tipos de ejercicio) y corrida completa de `./scripts/ci.sh`.
