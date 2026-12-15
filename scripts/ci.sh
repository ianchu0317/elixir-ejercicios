#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "==> 1/3 Construyendo imagen Docker..."
docker compose build

echo "==> 2/3 Validando el 100% de los ejercicios (starter falla, solución pasa)..."
docker compose run --rm app mix exercises.validate

echo "==> 3/3 Corriendo tests del backend y del runner aislado..."
docker run --rm \
  -v "$PWD/backend:/app" \
  -v "$PWD/sandbox:/opt/sandbox" \
  -e DOJO_SANDBOX_DIR=/opt/sandbox \
  -w /app \
  elixir:1.18-otp-27 \
  sh -c "mix local.hex --force >/dev/null && mix local.rebar --force >/dev/null && mix deps.get >/dev/null && mix test"

echo "✔ CI local completado sin errores."
