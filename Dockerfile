# syntax=docker/dockerfile:1

# ---------------------------------------------------------------------------
# Stage 1: build the static site (next.config.js sets output: 'export', so
# `next build` emits a fully static bundle in /app/out -- no Node runtime
# is needed to serve it).
# ---------------------------------------------------------------------------
FROM node:22-alpine AS build
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1

# Install deps first so this layer is reused when only source changes.
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build

# ---------------------------------------------------------------------------
# Stage 2: serve with nginx. Listens on $PORT (default 3000), rendered from
# docker/nginx.conf.template by the nginx image entrypoint at container start.
#
# -slim keeps only the nginx core (no njs/geoip/xslt modules we never load),
# which is ~31 MB instead of ~103 MB. The entrypoint still renders
# /etc/nginx/templates/*.template with envsubst, so ${PORT} keeps working.
# ---------------------------------------------------------------------------
FROM nginx:1.31-alpine-slim AS runtime
ENV PORT=3000

COPY docker/nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/out /usr/share/nginx/html

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null "http://127.0.0.1:${PORT}/healthz" || exit 1
