# __APP__

Application créée par `homelab app create` (modèle `node` : Fastify, Vite, Prisma, PostgreSQL).

## Développer
Depuis le workspace (VPN) :
```
homelab dev start __APP__ --ticket 1      # environnement isolé, base dédiée, Tilt
cd ~/work/__APP__-1 && claude
homelab pr open __APP__ --ticket 1         # PR + relecture demandée
```
- Adresse du ticket : `https://__APP__-1.dev.sroussigne.fr`
- Preview de la PR N : `https://__APP__-pr-N.dev.sroussigne.fr` (après la CI)
- Après fusion sur `main` : image publiée sur GHCR, staging mis à jour automatiquement (s'il est déclaré dans `homelab-gitops`).

## Conventions
- Base fournie par la plateforme : secret `homelab-db` (clé `uri`) ; aucun secret versionné.
- Migrations Prisma explicites (`pnpm db:migrate`, ressource `db-migrate` dans Tilt).
- `main` protégée : PR et validation du propriétaire obligatoires.
