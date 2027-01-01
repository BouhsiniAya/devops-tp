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

`[À compléter par D : procédure de retour arrière Terraform avec l'image du SHA 94bab3eac2d31a5694e1ebad83b4c5d500357c02]`
