# PROGRESO — Estado actual por módulo

Última actualización: **10 / 10 módulos completados y validados** (**69 ejercicios** en total, dentro del tope máximo definido para cada módulo).

---

## Progreso por módulo (orden de entrega completado)

| Orden | Módulo | Máximo | Hechos | Estado |
|---|---|---:|---:|---|
| 1 | `01-fundamentos` | 8 | 8 / 8 | **Listo** (`mix exercises.validate --only 01-fundamentos` → 8/8 OK; conserva `01-mesa-de-ordenes`) |
| 2 | `02-recursion` | 6 | 6 / 6 | **Listo** (`mix exercises.validate --only 02-recursion` → 6/6 OK) |
| 3 | `03-enum-y-pipelines` | 8 | 8 / 8 | **Listo** (`mix exercises.validate --only 03-enum-y-pipelines` → 8/8 OK) |
| 4 | `00-herramientas` | 3 | 3 / 3 | **Listo** (`mix exercises.validate --only 00-herramientas` → 3/3 OK) |
| 5 | `04-structs-y-modulos` | 5 | 5 / 5 | **Listo** (`mix exercises.validate --only 04-structs-y-modulos` → 5/5 OK; incluye `project` `04-mini-shop`) |
| 6 | `05-procesos` | 8 | 8 / 8 | **Listo** (`mix exercises.validate --only 05-procesos` → 8/8 OK; basado en `demos_procesos.ex` y conserva `06-dispensador-de-cupos`) |
| 7 | `06-procesos-con-estado` | 5 | 5 / 5 | **Listo** (`mix exercises.validate --only 06-procesos-con-estado` → 5/5 OK; incluye `project` `04-biblioteca-concurrente`) |
| 8 | `07-otp` | 10 | 10 / 10 | **Listo** (`mix exercises.validate --only 07-otp` → 10/10 OK) |
| 9 | `08-websockets-cowboy` | 6 | 6 / 6 | **Listo** (`mix exercises.validate --only 08-websockets-cowboy` → 6/6 OK; cliente real `:gun`) |
| 10 | `09-integrador` | 10 | 10 / 10 | **Listo** (`mix exercises.validate --only 09-integrador` → 10/10 OK; piezas independientes para el TP) |
| **Total** | **10 módulos** | **69** | **69 / 69** | **100 % validado** |

---

## Cómo levantar y usar la plataforma

```bash
docker compose up --build -d
# Abrí http://localhost:4000
```

## Comandos de autoría y validación rápida

- Validar un módulo puntual en paralelo:
  ```bash
  cd backend && mix exercises.validate --only 07-otp
  ```
- Validar los 69 ejercicios completos:
  ```bash
  cd backend && mix exercises.validate
  # o dentro del contenedor:
  docker compose run --rm app mix exercises.validate
  ```
- Crear el esqueleto de un ejercicio nuevo:
  ```bash
  cd backend && mix exercises.new 07-otp 11-mi-ejercicio --type implement
  ```
