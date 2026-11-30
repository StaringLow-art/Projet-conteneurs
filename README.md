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

## Prérequis

Poste Windows 10/11 64 bits avec la virtualisation activée (BIOS/UEFI) et 8 Go de RAM minimum (16 Go conseillés pour Kubernetes).

Installation (PowerShell, terminal **non administrateur**) :

```
wsl --install                      # terminal administrateur, puis redémarrer
winget install Docker.DockerDesktop
winget install Git.Git
winget install Kubernetes.kubectl
winget install Kubernetes.minikube
winget install Helm.Helm
```

Vérification : `docker version`, `git --version`, `kubectl version --client`, `minikube version`, `helm version`.

Récupération du projet :

```
git clone https://github.com/StaringLow-art/Projet-conteneurs.git
cd Projet-conteneurs
```

## Docker Compose

Créer un fichier `.env` (non versionné) à côté de `docker-compose.yml` :

```
POSTGRES_USER=<utilisateur>
POSTGRES_PASSWORD=<mot-de-passe>
POSTGRES_DB=conteneurs
```

Puis :

```
docker compose up -d --build
```

Site : http://localhost:8080 / Adminer : http://localhost:8083 (serveur : `projet-conteneurs-db`).

Une fois les tests terminés, arrêter l’application avant de passer à Kubernetes (les conteneurs et les données sont conservés, relance avec `docker compose start`) :

```
docker compose stop
```

Docker Compose et Kubernetes sont deux façons indépendantes de faire tourner la même application, chacune avec sa propre base de données.

## Kubernetes (Minikube)

```
minikube start --driver=docker --cpus=2 --memory=4096 --disk-size=20g
minikube addons enable ingress
minikube addons enable metrics-server
kubectl create namespace conteneurs
kubectl config set-context --current --namespace=conteneurs
kubectl create secret generic db-secret --from-literal=POSTGRES_USER=<utilisateur> --from-literal=POSTGRES_PASSWORD=<mot-de-passe>
kubectl apply -f k8s/
helm install projet-conteneurs ./helm/projet-conteneurs
```

Accès au site :

1. Ajouter la ligne `127.0.0.1 conteneurs.local` au fichier `C:\Windows\System32\drivers\etc\hosts` (éditeur ouvert en administrateur).
2. Lancer `minikube tunnel` dans un terminal administrateur et le laisser ouvert.
3. Ouvrir http://conteneurs.local.

Vérification : `kubectl get pods,svc,ingress,hpa`.

## Nouvelle version

1. Modifier le site, puis commit et push.
2. `git tag v<version>` puis `git push origin v<version>` : le pipeline publie `staringlow/projet-conteneurs:<version>`.
3. Mettre à jour `web.image.tag` dans `helm/projet-conteneurs/values.yaml`, puis `helm upgrade projet-conteneurs ./helm/projet-conteneurs`.
