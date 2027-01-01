# devops-tp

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
