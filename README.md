# Projet Conteneurs

Projet de formation IT4Net / EmploiLausanne (Ryan Cardamone) : conteneurisation d'un site web, de Docker jusqu'au déploiement sur Kubernetes avec un pipeline CI/CD.

## Contenu

| Élément | Rôle |
|---|---|
| `Site/` | Pages du site web (servies par nginx) |
| `Dockerfile` | Image du site : `staringlow/projet-conteneurs` |
| `docker-compose.yml` | Application multi-conteneurs : site (8080), PostgreSQL, Adminer (8083) |
| `k8s/` | Base de données PostgreSQL (ConfigMap, Service headless, StatefulSet) et RBAC |
| `helm/projet-conteneurs/` | Chart Helm de la partie web (Deployment, Service, Ingress, HPA) |
| `.github/workflows/build-push.yml` | Pipeline GitHub Actions : construit et publie l'image sur Docker Hub à chaque tag `v*` |

Les identifiants ne sont jamais dans le dépôt : fichier `.env` local (Compose), Secret `db-secret` (Kubernetes) et secrets GitHub (pipeline).

## Docker Compose

```
docker compose up -d --build
```

Le fichier `.env` (non versionné) doit contenir `POSTGRES_USER`, `POSTGRES_PASSWORD` et `POSTGRES_DB`.

## Kubernetes (Minikube)

```
minikube start
kubectl create namespace conteneurs
kubectl config set-context --current --namespace=conteneurs
kubectl create secret generic db-secret --from-literal=POSTGRES_USER=<utilisateur> --from-literal=POSTGRES_PASSWORD=<mot-de-passe>
kubectl apply -f k8s/
helm install projet-conteneurs ./helm/projet-conteneurs
```

Accès : `minikube tunnel` (terminal administrateur) et `127.0.0.1 conteneurs.local` dans le fichier hosts, puis http://conteneurs.local.

## Nouvelle version

1. Modifier le site, puis commit et push.
2. `git tag v<version>` puis `git push origin v<version>` : le pipeline publie `staringlow/projet-conteneurs:<version>`.
3. Mettre à jour `web.image.tag` dans `helm/projet-conteneurs/values.yaml`, puis `helm upgrade projet-conteneurs ./helm/projet-conteneurs`.
