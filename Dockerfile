# --- Etapa 1: compilación del frontend estático ------------------------------
FROM node:22-slim AS frontend-build
WORKDIR /frontend
COPY frontend/package.json frontend/package-lock.json* ./
RUN npm install --no-audit --no-fund
COPY frontend/ ./
RUN npm run build

# --- Etapa 2: dependencias y compilación Elixir (sandbox + plataforma) ------
FROM elixir:1.18-otp-27 AS elixir-build
ENV MIX_ENV=prod \
    MIX_HOME=/opt/mix \
    HEX_HOME=/opt/hex \
    LANG=C.UTF-8

RUN mix local.hex --force && mix local.rebar --force

# 2a. Proyecto sandbox precompilado (cowboy, jason, gun, DojoRunner, DojoTest)
WORKDIR /opt/sandbox
COPY sandbox/mix.exs sandbox/mix.lock* ./
RUN mix do deps.get --only prod, deps.compile
COPY sandbox/ ./
RUN mix compile

# 2b. Backend de la plataforma (:dojo)
WORKDIR /opt/app
COPY backend/mix.exs backend/mix.lock* ./
COPY backend/config ./config
RUN mix do deps.get --only prod, deps.compile
COPY backend/ ./
RUN mix compile

# --- Etapa 3: imagen final offline ------------------------------------------
FROM elixir:1.18-otp-27 AS runtime
ENV MIX_ENV=prod \
    MIX_HOME=/opt/mix \
    HEX_HOME=/opt/hex \
    LANG=C.UTF-8 \
    DOJO_PORT=4000 \
    DOJO_DATA_DIR=/data \
    DOJO_STATIC_DIR=/opt/static \
    DOJO_SANDBOX_DIR=/opt/sandbox \
    DOJO_RUNS_DIR=/tmp/dojo-runs \
    DOJO_SANDBOX_USER=sandbox

RUN useradd --system --no-create-home --shell /usr/sbin/nologin sandbox

COPY --from=elixir-build /opt/mix /opt/mix
COPY --from=elixir-build /opt/hex /opt/hex
COPY --from=elixir-build /opt/sandbox /opt/sandbox
COPY --from=elixir-build /opt/app /opt/app
COPY --from=frontend-build /frontend/dist /opt/static

RUN chmod -R a+rX /opt/sandbox && \
    chmod 0700 /opt/app && \
    mkdir -p /data /tmp/dojo-runs && \
    chmod 0700 /data && \
    chmod 0711 /tmp/dojo-runs

RUN printf '#!/bin/sh\nset -e\nmkdir -p /data /tmp/dojo-runs\nchmod 0700 /data\nchmod 0711 /tmp/dojo-runs\nexec "$@"\n' > /usr/local/bin/dojo-entrypoint && \
    chmod +x /usr/local/bin/dojo-entrypoint

WORKDIR /opt/app
EXPOSE 4000
ENTRYPOINT ["/usr/local/bin/dojo-entrypoint"]
CMD ["mix", "run", "--no-halt", "--no-deps-check", "--no-compile"]
