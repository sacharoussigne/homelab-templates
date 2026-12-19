# homelab-templates

Modèles Next.js, Node.js, .NET, devcontainers, Tiltfiles et workflows GitHub Actions réutilisables. Aucun secret, aucune permission PROD par défaut.

Dépôt initial documentaire. Référence architecturale : homelab-infrastructure/docs/. Ne pas implémenter avant la phase approuvée.

## Extension v1.1
Prévoir scaffolding reproductible des applications standard : Dockerfile DEV/PROD, hot reload adapté, CI réutilisable, Helm, migrations, health checks et documentation. Aucun secret PROD dans les templates ou builds PR. Voir homelab-infrastructure/docs/IDP.md.

## Contenu (phase 04)
- `.github/workflows/ci-node.yml` : workflow réutilisable (tests et image finale construits depuis le Dockerfile, analyse Trivy en binaire vérifié, publication GHCR depuis la branche par défaut : tag `sha-<commit>`). Depuis la 05c, il publie aussi des **images de preview** pour les PR du dépôt lui-même (jamais d'un fork), avec le tag `pr-<N>-<sha court>`, réservées au DEV. Actions épinglées par SHA.
- `charts/app` : chart Helm générique (image par digest obligatoire, non-root, système de fichiers en lecture seule, sondes de santé, Job de migrations PreSync optionnel).

Le Dockerfile de l'application doit fournir les étapes `test` et `runtime`. Exemple : `homelab-pilot`.

## Modèles d'application (phase 05c)
- `templates/node/` : Fastify, Vite, Prisma et PostgreSQL, tiré de `homelab-pilot`. Utilisé par `homelab app create <nom> --template node` (ADR 0008).
  - Marqueurs remplacés à la création : `__APP__` (nom de l'application) et `__TEMPLATES_REF__` (commit de ce dépôt, qui épingle la CI).
  - `__NAMESPACE__`, `__HOST__` et `__DB_SECRET__` sont remplis par le Tiltfile (convention DEV).
  - Le Tiltfile refuse de démarrer sans `homelab dev start`.
