# devops-tp

Application Flask de gestion de tâches avec métriques Prometheus, conteneurisée avec Docker, déployée avec Terraform et orchestrée via un pipeline CI/CD GitHub Actions.

## Équipe et rôles

| Rôle | Surnom | Compte GitHub | Responsabilités |
| --- | --- | --- | --- |
| **A** | Le Capitaine | `@BouhsiniAya` | Application Flask (`app.py`), tests (`tests/`), dépôt Git, protection des branches, releases |
| **B** | Le Maître des Conteneurs | `@Hatim444-prog` | `Dockerfile`, `docker-compose.yml`, Prometheus, job `docker` |
| **C** | Le Gardien du Pipeline | `@ghizlane27` | CI (`quality`, `security`), pre-commit, Dependabot |
| **D** | L'Architecte du Cloud | `@Amine-NAHLI` | Terraform (`infra/`), jobs `terraform` et `deploy` |

## Commandes Python

```bash
# Créer et activer l'environnement virtuel
python -m venv .venv
# Linux / macOS :
source .venv/bin/activate
# Windows (PowerShell) :
.venv\Scripts\Activate.ps1

# Installer les dépendances
pip install -r requirements.txt -r requirements-dev.txt

# Lancer l'application
python app.py

# Vérifier l'application
curl http://localhost:5000/health
curl http://localhost:5000/about

# Qualité, tests et sécurité
ruff check .
pytest --cov=app --cov-fail-under=70
bandit -r app.py
pip-audit -r requirements.txt
```

## Docker

### Utiliser l'image publiée (GHCR)

```bash
docker pull ghcr.io/bouhsiniaya/devops-tp:latest
docker run --rm -p 5000:5000 ghcr.io/bouhsiniaya/devops-tp:latest
```

Sur Mac Apple Silicon, ajouter `--platform linux/amd64` aux deux commandes.

Vérifier que l'application répond : <http://localhost:5000/health> doit renvoyer `{"status":"ok"}`.

### Lancer l'application et Prometheus en local

```bash
docker compose up -d --build
docker compose down
```

- Application : <http://localhost:5000>
- Prometheus : <http://localhost:9090/targets> (la cible `tp-app` doit être `UP`)

## Infrastructure & Déploiement (Terraform)

Les fichiers d’infrastructure se trouvent dans le dossier `infra/` (`main.tf`, `variables.tf`, `outputs.tf`).

### Validation locale

```bash
cd infra
terraform fmt
terraform init
terraform validate
```

### Déploiement staging (workspace `default`, port `8080`)

```bash
cd infra
terraform init
terraform plan -var image=ghcr.io/bouhsiniaya/devops-tp:latest
terraform apply -var image=ghcr.io/bouhsiniaya/devops-tp:latest
curl http://localhost:8080/health
terraform destroy -var image=ghcr.io/bouhsiniaya/devops-tp:latest
```

### Déploiement production (workspace `production`, port `8081`)

```bash
cd infra
terraform workspace new production
terraform apply -var image=ghcr.io/bouhsiniaya/devops-tp:latest -var environment=production -var external_port=8081
curl http://localhost:8081/health
terraform destroy -var image=ghcr.io/bouhsiniaya/devops-tp:latest -var environment=production -var external_port=8081
terraform workspace select default
```

## Difficultés rencontrées par l’équipe

- **Blocage du job `docker` par Trivy (`CVE-2026-24049` et `CVE-2025-47273`) :** l’image `python:3.11-slim` contenait des paquets vulnérables et `pip 26.x` embarquait un SBOM interne (`pip/_vendor/bom.cdx.json`) détecté par Trivy. *Solution :* mise à jour système (`apt-get update && apt-get upgrade -y`), suppression de `pip`, `setuptools`, `wheel` et `ensurepip` dans l’étape finale du `Dockerfile`, et ajout de l’utilisateur non-root `appuser` + `HEALTHCHECK`.
- **Ciblage des Pull Requests (`main` vs `develop`) :** certaines PR ayant ciblé `main` au lieu de `develop`, les branches se sont temporairement désynchronisées. *Solution :* vérification systématique de `base: develop` sur les PR de fonctionnalités et resynchronisation via `origin/main`.
- **Environnement Windows (Docker Desktop & Terraform) :** démarrage bloqué de Docker Engine sous WSL2 (résolu via `wsl --shutdown` et redémarrage) et prise en compte du `PATH` de Terraform dans les terminaux intégrés.
- **Visibilité GHCR :** le paquet devait être passé en visibilité **Public** après la phase P5 afin que Terraform en local et le job `deploy` puissent tirer l’image sans erreur d’authentification.


## Pipeline CI/CD

![CI](https://github.com/BouhsiniAya/devops-tp/actions/workflows/ci.yml/badge.svg?branch=main)

Les pull requests vers `develop` et `main` déclenchent les contrôles. Chaque push sur `main` lance aussi la publication et le déploiement de test.

```mermaid
flowchart LR
    A[PR vers develop ou main / push sur main] --> Q[quality]
    A --> S[security]
    A --> T[terraform]
    Q --> D[docker]
    S --> D
    D -->|push sur main| P[deploy]
    T -->|push sur main| P
```

| Job | Rôle |
| --- | --- |
| quality | Ruff vérifie le code. Pytest exécute les tests avec un seuil de couverture de 70 %. Bandit examine le code Python et pip-audit contrôle les dépendances. |
| security | Gitleaks contrôle l’historique Git. Trivy analyse les fichiers et fait échouer le job en présence de résultats HIGH ou CRITICAL. |
| docker | Après quality et security, construit et contrôle l’image avec Trivy. Sur un push vers main, publie sur GHCR avec le SHA du commit et le tag latest. |
| terraform | Vérifie le format et la validité de la configuration dans infra, puis lance Trivy sur cette configuration. |
| deploy | Après docker et terraform, sur un push vers main, déploie l’image du commit, vérifie /health et lance le nettoyage même en cas d’échec. |

### Vérification locale

Depuis la racine du dépôt, dans un environnement Python 3.11 activé :

```sh
python -m pip install -r requirements.txt -r requirements-dev.txt pre-commit
pre-commit install
pre-commit run --all-files
python -m pytest --cov=app --cov-fail-under=70
```

Dependabot propose chaque semaine les mises à jour de pip et des actions GitHub vers `develop`.
