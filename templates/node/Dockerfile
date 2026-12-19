# Image finale (CI : homelab-templates ci-node). Étapes : deps → test → build → runtime.
FROM node:26.15.0-trixie-slim@sha256:d1bc497dd8ceb2b022365a924f667bca16d1cfe64079911ede70f426a8346818 AS base
RUN npm install -g pnpm@12.29.0
WORKDIR /app
RUN chown node:node /app
USER node

FROM base AS deps
COPY --chown=node:node package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

FROM deps AS test
COPY --chown=node:node . .
RUN pnpm db:generate && pnpm typecheck && pnpm test

FROM deps AS build
COPY --chown=node:node . .
RUN pnpm db:generate && pnpm build

FROM base AS prod-deps
COPY --chown=node:node package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile --prod

FROM node:26.15.0-trixie-slim@sha256:d1bc497dd8ceb2b022365a924f667bca16d1cfe64079911ede70f426a8346818 AS runtime
ENV NODE_ENV=production STATIC_DIR=/app/dist/web
WORKDIR /app
COPY --from=prod-deps --chown=root:root /app/node_modules ./node_modules
COPY --from=build --chown=root:root /app/dist ./dist
COPY --chown=root:root package.json prisma.config.ts ./
COPY --chown=root:root prisma ./prisma
USER node
EXPOSE 3000
CMD ["node", "dist/server.js"]
