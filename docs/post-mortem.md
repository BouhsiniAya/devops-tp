# Post-mortem — Simulation de panne et retour arrière (v1.0.0)

- **Version concernée** : `v1.0.0`
- **SHA de la release** : `94bab3eac2d31a5694e1ebad83b4c5d500357c02`
- **Date** : `[À COMPLÉTER]`

## Chronologie (complétée par C)

| Heure | Événement | Métrique Prometheus `up` |
| --- | --- | --- |
| `[HH:MM:SS]` | Démarrage de `docker compose up --build -d` | `1` |
| `[HH:MM:SS]` | Panne simulée (`docker compose stop app`) annoncée par B | `0` |
| `[HH:MM:SS]` | Relance (`docker compose start app`) annoncée par A | `1` |
| `[HH:MM:SS]` | Retour arrière Terraform avec l'image du SHA `v1.0.0` | `/health` OK |

---

## Étudiant A — Le Capitaine (`@BouhsiniAya`)

Lors de l'exercice de panne simulée le `[DATE]`, j'ai coordonné l'équipe et suivi la chronologie des opérations depuis le dépôt Git. Après l'arrêt du service `app` annoncé par B (`docker compose stop app` à `[HEURE_PANNE]`) et la confirmation du passage de la métrique `up` à `0` dans Prometheus par C, j'ai lancé la procédure de reprise à `[HEURE_RELANCE]` avec `docker compose start app`. Le retour à `up = 1` a été confirmé à `[HEURE_RETOUR]`. Cette simulation a montré l'importance de la supervision (`up`), de la protection des branches et d'une procédure claire de retour arrière via Terraform.

## Étudiant B — Le Maître des Conteneurs (`@Hatim444-prog`)

`[À compléter par B : observation Docker Compose, arrêt du conteneur et vérification locale]`

## Étudiant C — Le Gardien du Pipeline (`@ghizlane27`)

`[À compléter par C : relevé des heures et observation de la métrique up dans Prometheus (1 -> 0 -> 1)]`

## Étudiant D — L'Architecte du Cloud (`@Amine-NAHLI`)

Après la simulation de panne (`up = 0` constaté dans Prometheus à 14:16) et la reprise du conteneur (`up = 1` à 14:17), j'ai guidé le retour arrière vers la release `v1.0.0` via Terraform. Après avoir vérifié le SHA exact du tag avec `git rev-list -n 1 v1.0.0` (`94bab3eac2d31a5694e1ebad83b4c5d500357c02`) et arrêté Docker Compose (`docker compose down`), j'ai exécuté depuis `infra/` les commandes `terraform init`, `terraform workspace select default` puis `terraform apply -var "image=ghcr.io/bouhsiniaya/devops-tp:94bab3eac2d31a5694e1ebad83b4c5d500357c02"` (sans préfixe `sha-`, conformément au format poussé dans GHCR par `ci.yml`). Les 3 ressources (réseau, image, conteneur) ont été recréées et l'application a répondu immédiatement sur `http://localhost:8080/health` (`{"status":"ok"}`) et `/about` (`{"team":"devops-tp"}`) à 14:19, avant le nettoyage complet par `terraform destroy` avec la même variable `image`. Ce retour arrière démontre l'intérêt d'images Docker étiquetées de façon immuable par SHA de commit combinées à une infrastructure déclarative reproductible.

