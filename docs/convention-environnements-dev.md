# Convention des environnements DEV (`homelab dev start`)

`homelab dev start <app> --ticket N`, lancé sur le workspace, prépare pour chaque ticket :
- le namespace `dev-<app>-N` (quotas, isolation réseau, droits « edit » pour Claude DEV) ;
- la base `<app>_N` et son rôle, avec le secret **`homelab-db`** (clé `uri`) ;
- le worktree `~/work/<app>-N` (branche `ticket-N`) ;
- Tilt dans la session tmux `<app>-N`.

Il exporte trois variables, que **le Tiltfile de l'application doit lire** :

| Variable | Exemple | Usage |
|---|---|---|
| `HOMELAB_NAMESPACE` | `dev-pilot-42` | namespace de tous les objets |
| `HOMELAB_HOST` | `pilot-42.dev.sroussigne.fr` | hôte de l'Ingress (HTTPS par le certificat joker) |
| `HOMELAB_DB_SECRET` | `homelab-db` | secret de connexion à la base (clé `uri`) |

## Mise en œuvre de référence
`homelab-pilot` (`Tiltfile`, `k8s/dev.yaml`, `vite.config.ts`) :
- le manifeste DEV contient les marqueurs `__NAMESPACE__`, `__HOST__` et `__DB_SECRET__`, remplacés par le Tiltfile :
  ```python
  NS = os.getenv('HOMELAB_NAMESPACE', 'dev-<app>')
  HOST = os.getenv('HOMELAB_HOST', '<app>.dev.sroussigne.fr')
  DB_SECRET = os.getenv('HOMELAB_DB_SECRET', '<app>-db')
  k8s_yaml(blob(str(read_file('k8s/dev.yaml')).replace('__NAMESPACE__', NS).replace('__HOST__', HOST).replace('__DB_SECRET__', DB_SECRET)))
  ```
- toute commande `kubectl` du Tiltfile cible `-n ' + NS` ;
- un serveur de développement qui filtre les hôtes (Vite) accepte `.dev.sroussigne.fr`.

Le squelette complet généré par `homelab app register` (phase 05c) reprendra cette convention.
