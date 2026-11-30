# Ndaje

[![Ndaje API CI](https://github.com/CheikhMbackeDiop/Ndaje/actions/workflows/ci.yml/badge.svg)](https://github.com/CheikhMbackeDiop/Ndaje/actions/workflows/ci.yml)

🚧 En construction...

Ndaje est une plateforme de billetterie pour les événements à places limitées. Les organisateurs publient leurs événements, les participants réservent leur place et reçoivent leur billet, sans risque de vente au-delà de la capacité.

La version `v0.1.0` met en place les fondations techniques : l'API et sa base de données, la conteneurisation, l'infrastructure AWS et le déploiement automatique.

## Stack

- **API** : Java 21, Spring Boot 4, Spring Data JPA, Flyway, Actuator
- **Base de données** : PostgreSQL 17
- **Conteneurs** : Docker (build multi-stage), Docker Compose
- **Tests** : JUnit 5, Testcontainers
- **CI/CD** : GitHub Actions, authentification AWS par OIDC (sans clé)
- **Infrastructure** : Terraform, AWS (ECR, EC2, IAM, SSM, S3)

## Architecture

```
git push (main)
   │
   ▼
GitHub Actions ── tests (Testcontainers) ── build de l'image
   │  OIDC (rôle IAM temporaire)
   ▼
ECR (image taguée par commit) ──▶ EC2 : docker compose (API + PostgreSQL)
                                    ▲
                                    └─ déploiement lancé via SSM Run Command
```

## Lancer le projet en local

Prérequis : Docker Desktop.

1. Créer un fichier `.env` à la racine :
   ```
   POSTGRES_USER=ndaje
   POSTGRES_PASSWORD=choisir-un-mot-de-passe
   POSTGRES_DB=ndaje
   ```
2. Démarrer la base et l'API :
   ```
   docker compose up -d --build
   ```
3. Vérifier : http://localhost:8080/actuator/health

## Tests

```
./mvnw verify
```

Les tests démarrent leur propre PostgreSQL 17 avec Testcontainers (Docker doit être lancé).

## Infrastructure

Le dossier `infra/` décrit l'infrastructure AWS avec Terraform :

- `infra/bootstrap` : bucket S3 de l'état Terraform (versionné, chiffré, privé)
- `infra/main` : registre ECR, rôle OIDC pour GitHub Actions, serveur EC2 et ses droits

## Déploiement

À chaque push sur `main`, après des tests verts, le pipeline construit l'image, l'envoie dans ECR, puis relance l'API sur le serveur via SSM. Aucune clé AWS ni accès SSH n'est stocké dans GitHub.

## Feuille de route

- [x] v0.1.0 : fondations techniques et déploiement continu
- [ ] Événements : création, publication, recherche paginée
- [ ] Sécurité : inscription, connexion, rôles (JWT)
- [ ] Réservations sans survente (verrou optimiste)
