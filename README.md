# Elixir Dojo — Plataforma local de práctica de Elixir y OTP

Aplicación web **100 % local y offline** para aprender Elixir y OTP resolviendo ejercicios prácticos con `ExUnit`.

> **Aviso de seguridad (uso exclusivamente local):** esta aplicación compila y ejecuta código arbitrario escrito por quien la usa (en procesos aislados del sistema operativo con usuario sin privilegios, timeout y límite de memoria). Está diseñada **solo para uso personal en tu máquina** y publica el puerto únicamente en `127.0.0.1`. No la expongas a Internet ni a redes compartidas.

## Requisitos

- Docker y Docker Compose (`docker compose version`). No necesitás tener Elixir ni Node instalados en tu sistema.

## Ejecución rápida

```bash
docker compose up --build
```

Abrí **http://localhost:4000** en el navegador.

Para detenerla sin perder tu progreso:

```bash
docker compose down
```

Todo tu código autoguardado, historial de intentos, pistas usadas y ejercicios resueltos se guardan en una base SQLite dentro del volumen nombrado `elixir_dojo_data` y sobreviven a reinicios y a `docker compose down`.

## Backup, restauración y reinicio del progreso

- **Desde la interfaz (barra lateral izquierda):**
  - **Exportar JSON:** descarga un archivo `progreso-elixir-dojo.json` con todo tu código e historial.
  - **Importar:** restaura un JSON exportado previamente.
  - **Borrar todo:** limpia todo el progreso previa confirmación.
- **Desde la terminal (copia directa de SQLite o borrado completo del volumen):**
  ```bash
  # Backup del archivo SQLite
  docker compose cp app:/data/dojo.sqlite3 ./backup-dojo.sqlite3

  # Reset completo eliminando el volumen nombrado
  docker compose down -v
  ```

## Validación automática de ejercicios (`mix exercises.validate`)

Para verificar que **todos** los ejercicios cumplen el contrato de calidad (el código inicial falla los tests, la solución de referencia pasa y, en ejercicios de escribir tests, todos los bugs son detectados):

```bash
docker compose run --rm app mix exercises.validate
```

Podés validar un único módulo en paralelo con `--only`:

```bash
docker compose run --rm app mix exercises.validate --only 05-procesos
```

## Cómo agregar un ejercicio nuevo

Podés generar el esqueleto inicial con `mix exercises.new <modulo> <slug> --type predict|complete|implement|find_bug`, o crear manualmente una carpeta en `backend/priv/exercises/<NN-modulo>/<NN-slug>/` con esta estructura:

```text
backend/priv/exercises/01-fundamentos/02-mi-ejercicio/
├── exercise.md
├── starter/
│   └── lib/mi_modulo.ex
├── tests/
│   └── mi_modulo_test.exs
└── solution/
    └── lib/mi_modulo.ex
```

`exercise.md` lleva metadatos en YAML (frontmatter), el enunciado y 2 o 3 pistas progresivas separadas por `## Pista 1`, `## Pista 2` (y opcionalmente `## Pista 3`):

```markdown
---
title: "Título del ejercicio"
type: implement          # predict | complete | implement | find_bug | project | write_tests
main_file: lib/mi_modulo.ex
timeout_ms: 10000
---
## Enunciado
...

## Pista 1
Orientación conceptual.

## Pista 2
Pista concreta.

## Pista 3
Esqueleto casi completo.
```

Después reconstruí y validá con `docker compose build && docker compose run --rm app mix exercises.validate`.
