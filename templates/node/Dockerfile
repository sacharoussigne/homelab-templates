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
# Allègement (environ 190 Mo sur disque, image de 608 à 416 Mo) : la CLI Prisma ne sert en production qu'à « migrate deploy ».
# Retirés : l'interface de Prisma Studio et ses dépendances (React…), la base locale de « prisma dev »
# (PGlite), les moteurs des bases autres que PostgreSQL, les cartes de source et les déclarations TypeScript.
# Ne pas retirer @prisma/studio-core ni @prisma/dev : la CLI les charge au démarrage.
RUN pnpm install --frozen-lockfile --prod \
 && cd node_modules/.pnpm \
 && rm -rf @electric-sql+pglite* react@* react-dom@* @radix-ui+* @visx+* elkjs@* @types+react@* \
    @prisma+studio-core@*/node_modules/@prisma/studio-core/dist/ui \
 && find . -type f \( -name 'query_compiler_*' -o -name 'query_engine_*' \) ! -name '*postgresql*' -delete \
 && find . -type f \( -name '*.map' -o -name '*.d.ts' -o -name '*.d.mts' -o -name '*.d.cts' \) -delete \
 && find /app/node_modules -xtype l -delete

FROM node:26.15.0-trixie-slim@sha256:d1bc497dd8ceb2b022365a924f667bca16d1cfe64079911ede70f426a8346818 AS runtime
# npm, npx et corepack ne servent pas à l'exécution (moins de poids, moins de failles signalées par Trivy).
RUN rm -rf /usr/local/lib/node_modules /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack
ENV NODE_ENV=production STATIC_DIR=/app/dist/web
WORKDIR /app
COPY --from=prod-deps --chown=root:root /app/node_modules ./node_modules
COPY --from=build --chown=root:root /app/dist ./dist
COPY --chown=root:root package.json prisma.config.ts ./
COPY --chown=root:root prisma ./prisma
USER node
EXPOSE 3000
CMD ["node", "dist/server.js"]
