# homelab-templates

Modèles Next.js, Node.js, .NET, devcontainers, Tiltfiles et workflows GitHub Actions réutilisables. Aucun secret, aucune permission PROD par défaut.

Dépôt initial documentaire. Référence architecturale : homelab-infrastructure/docs/. Ne pas implémenter avant la phase approuvée.

## Extension v1.1
Prévoir scaffolding reproductible des applications standard : Dockerfile DEV/PROD, hot reload adapté, CI réutilisable, Helm, migrations, health checks et documentation. Aucun secret PROD dans les templates ou builds PR. Voir homelab-infrastructure/docs/IDP.md.

## Contenu (phase 04)
- `.github/workflows/ci-node.yml` : workflow réutilisable (tests et image finale construits depuis le Dockerfile, analyse Trivy en binaire vérifié, publication GHCR par digest depuis la branche par défaut uniquement). Actions épinglées par SHA.
- `charts/app` : chart Helm générique (image par digest obligatoire, non-root, système de fichiers en lecture seule, sondes de santé, Job de migrations PreSync optionnel).

Le Dockerfile de l'application doit fournir les étapes `test` et `runtime`. Exemple : `homelab-pilot`.
