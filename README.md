# Projet Conteneurs

Projet de formation IT4Net / EmploiLausanne : conteneurisation d'un site web, de Docker jusqu'au déploiement sur Kubernetes avec un pipeline CI/CD.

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


## Désinstallation complète

⚠️ Supprime aussi toutes les données de la base (Compose et Kubernetes).

Suppression de tout **Docker Compose**, depuis le dossier du projet :

```
docker compose down -v --rmi all
```

Suppression du cluster **Kubernetes** :

```
minikube delete --all --purge
```

Nettoyage complet de **Docker** (images nginx, postgres, adminer, registry, alpine, etc.).
⚠️ Supprime **toutes** les images et tous les volumes inutilisés du poste, pas seulement ceux du projet :

```
docker system prune -a --volumes
```

Désinstallation de toutes les installations effectuées pour le projet (Git est facultatif s'il sert à autre chose) :

```
winget uninstall Helm.Helm
winget uninstall Kubernetes.minikube
winget uninstall Kubernetes.kubectl
winget uninstall Git.Git
winget uninstall Docker.DockerDesktop
```

Suppression de la distribution **WSL** de Docker Desktop, si elle est encore présente, puis de **WSL** (terminal administrateur) :

```
wsl -l -v                           # Contrôle : docker-desktop est-il encore là ?
wsl --unregister docker-desktop     # seulement si elle apparaît encore
wsl --uninstall
```

Pour terminer :

1. Retirer la ligne `127.0.0.1 conteneurs.local` du fichier `C:\Windows\System32\drivers\etc\hosts`.
2. Décocher « Sous-système Windows pour Linux » et « Plateforme de machine virtuelle » (`Windows + R`, puis `optionalfeatures`).
3. Supprimer les dossiers `.kube`, `.minikube` et `.docker` du profil utilisateur.
4. Supprimer le dossier complet du projet, puis redémarrer.

À présent, votre poste de travail est similaire à celui où le projet n'avait pas été mis en place.
