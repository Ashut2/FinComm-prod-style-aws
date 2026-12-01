# Copyright The OpenTelemetry Authors
# SPDX-License-Identifier: Apache-2.0

FROM docker.io/library/node:25.9.0-slim@sha256:81db02c4b671288a03915da9534dbd54f96d0e7c24d80ccc54f5b36b2e684370 AS builder

WORKDIR /app

ARG PRODUCT_CATALOG_ADDR
ARG RECOMMENDATION_ADDR
ENV PRODUCT_CATALOG_ADDR=${PRODUCT_CATALOG_ADDR}
ENV RECOMMENDATION_ADDR=${RECOMMENDATION_ADDR}

COPY ./package.json package.json
COPY ./package-lock.json package-lock.json

RUN npm ci

COPY ./components/ components/
COPY ./gateways/ gateways/
COPY ./pages/ pages/
COPY ./protos/ protos/
COPY ./providers/ providers/
COPY ./services/ services/
COPY ./styles/ styles/
COPY ./types/ types/

COPY ./utils/enums/ utils/enums/
COPY ./utils/telemetry/ utils/telemetry/
COPY ./utils/imageLoader.js utils/imageLoader.js
COPY ./utils/Request.ts utils/Request.ts

COPY ./next.config.js next.config.js
COPY ./tsconfig.json tsconfig.json

RUN npm run build

# -----------------------------------------------------------------------------

FROM docker.io/library/node:25.9.0-slim@sha256:81db02c4b671288a03915da9534dbd54f96d0e7c24d80ccc54f5b36b2e684370 AS deps

WORKDIR /app

COPY ./package.json package.json
COPY ./package-lock.json package-lock.json

RUN npm ci --omit=dev

# -----------------------------------------------------------------------------

FROM gcr.io/distroless/nodejs24-debian13:nonroot@sha256:bb6b03d81066993293a10feda7250e8e1cc034035fe9b61cfceededa7c8bf04d

WORKDIR /app

COPY --from=builder /app/.next/standalone/ ./
COPY --from=builder /app/.next/static/ .next/static/

COPY --from=deps /app/node_modules/ node_modules/

COPY ./public/ public/

COPY ./utils/telemetry/Instrumentation.js Instrumentation.js

ARG FRONTEND_PORT=8080
EXPOSE ${FRONTEND_PORT}

CMD ["--require=./Instrumentation.js", "server.js"]
