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