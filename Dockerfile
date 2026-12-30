ARG NODE_IMAGE=node:24-alpine

FROM ${NODE_IMAGE} AS base

ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable

WORKDIR /app

# -------------------

FROM base AS deps

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
  pnpm install --ignore-scripts --frozen-lockfile

# -------------------

FROM base AS prod-deps

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
  pnpm install --ignore-scripts --prod --frozen-lockfile

# -------------------

FROM deps AS build

COPY tsconfig.json ./
COPY api ./api

RUN pnpm run build

# -------------------

FROM ${NODE_IMAGE} AS runtime

RUN apk add --no-cache tini

ENV NODE_ENV=production

WORKDIR /app

COPY --from=prod-deps /app/node_modules /app/node_modules
COPY --from=prod-deps /app/package.json /app/package.json
COPY --from=build /app/dist /app/dist
COPY public ./public

USER node

EXPOSE 3000

ENTRYPOINT ["/sbin/tini", "--"]
CMD [ "node", "dist/server.js" ]
