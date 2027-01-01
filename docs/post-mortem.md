# Post-mortem — Simulation de panne et retour arrière (v1.0.0)

- **Version concernée** : `v1.0.0`
- **SHA de la release** : `94bab3eac2d31a5694e1ebad83b4c5d500357c02`
- **Date** : `01/01/2027`

## Chronologie (complétée par C)

| Heure UTC (poste C) | Événement | Mesure de disponibilité |
| --- | --- | --- |
| 15:56:40 | Vérification de la pile avec `docker compose up --build -d` | `1` à 15:56:41 |
| 15:57:08 | Arrêt local avec `docker compose stop app` | `0` à 15:57:11, confirmé à 15:57:19 |
| 15:57:19 | Relance avec `docker compose start app` | `1` à 15:57:21 |
| 15:57:48 | Déploiement Terraform de l’image du SHA de `v1.0.0` | `/health` et `/about` sur le port 8080 ont répondu HTTP 200 à 15:58:00 |

---

## Étudiant A — Le Capitaine (`@BouhsiniAya`)

Lors de l'exercice de panne simulée le `01/01/2027`, j'ai coordonné l'équipe et suivi la chronologie des opérations depuis le dépôt Git. Après l'arrêt du service `app` annoncé par B (`docker compose stop app`, `up = 0` constaté à `14:16`) et la confirmation du passage de la métrique `up` à `0` dans Prometheus par C, j'ai lancé la procédure de reprise avec `docker compose start app`. Le retour à `up = 1` a été confirmé à `14:17`. Cette simulation a montré l'importance de la supervision (`up`), de la protection des branches et d'une procédure claire de retour arrière via Terraform.

## Étudiant B — Le Maître des Conteneurs (`@Hatim444-prog`)

Sur mon poste, la simulation a été exécutée le 1er janvier 2027 (heures en UTC). Après `docker compose up -d`, `/health` répondait `{"status":"ok"}` sur le port 5000 et la cible `tp-app` était à `up = 1`. La commande `docker compose stop app`, lancée à 22:53:01, a arrêté proprement le conteneur `app` (code de sortie 0) à 22:53:03, tandis que Prometheus continuait de fonctionner. Le port 5000 refusait alors les connexions et Prometheus a enregistré deux collectes en échec (`up = 0`), à 22:53:06 et 22:53:11. Après `docker compose start app` à 22:53:13, la collecte de 22:53:16 est repassée à `up = 1` et `/health` répondait de nouveau. La politique `restart: unless-stopped` n'a pas relancé le conteneur, car elle ne s'applique pas après un arrêt manuel : la relance a donc dû être explicite. Après `docker compose down`, l'image de la release `v1.0.0`, désignée par son SHA, a été déployée avec Terraform : 3 ressources créées, `/health` et `/about` fonctionnels sur le port 8080 à 22:53:23, puis nettoyage par `terraform destroy`. Cet exercice montre l'intérêt de superviser l'application depuis un conteneur séparé, qui reste disponible pour détecter la panne.

## Étudiant C — Le Gardien du Pipeline (`@ghizlane27`)

Sur mon poste, j’ai suivi la cible `app:5000` avec la requête `up{job="tp-app"}`. Les heures du tableau correspondent à mon exécution locale du 1er janvier 2027 en UTC. Prometheus a enregistré deux échecs de collecte consécutifs, à 15:57:11 et à 15:57:16. Après la relance, la première collecte réussie à 15:57:21 a confirmé le retour de la cible. Environ dix secondes séparent le premier échec du retour à 1, avec une collecte toutes les cinq secondes. J’ai ensuite vérifié la réponse `{"status":"ok"}` de `/health` après le retour arrière Terraform, puis nettoyé les trois ressources de test.

## Étudiant D — L'Architecte du Cloud (`@Amine-NAHLI`)

Après la simulation de panne (`up = 0` constaté dans Prometheus à 14:16) et la reprise du conteneur (`up = 1` à 14:17), j'ai guidé le retour arrière vers la release `v1.0.0` via Terraform. Après avoir vérifié le SHA exact du tag avec `git rev-list -n 1 v1.0.0` (`94bab3eac2d31a5694e1ebad83b4c5d500357c02`) et arrêté Docker Compose (`docker compose down`), j'ai exécuté depuis `infra/` les commandes `terraform init`, `terraform workspace select default` puis `terraform apply -var "image=ghcr.io/bouhsiniaya/devops-tp:94bab3eac2d31a5694e1ebad83b4c5d500357c02"` (sans préfixe `sha-`, conformément au format poussé dans GHCR par `ci.yml`). Les 3 ressources (réseau, image, conteneur) ont été recréées et l'application a répondu immédiatement sur `http://localhost:8080/health` (`{"status":"ok"}`) et `/about` (`{"team":"devops-tp"}`) à 14:19, avant le nettoyage complet par `terraform destroy` avec la même variable `image`. Ce retour arrière démontre l'intérêt d'images Docker étiquetées de façon immuable par SHA de commit combinées à une infrastructure déclarative reproductible.

