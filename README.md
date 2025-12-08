# practice-sb-docker-helm-terraform

[![CI/CD](https://github.com/g-personal-web/practice-sb-docker-helm-terraform/actions/workflows/ci-cd.yml/badge.svg)](https://github.com/g-personal-web/practice-sb-docker-helm-terraform/actions)

A small Spring Boot example application prepared for Docker, Helm, and Terraform experimentation.

This repository contains a minimal Spring Boot service in the `startup/` folder plus a `Dockerfile` so you can build a container image and experiment with Helm charts and Terraform provisioning.

**Contents**
- `startup/` : Spring Boot application source, `pom.xml`, and `Dockerfile`.

**Quick Overview**

This is a standard Maven Spring Boot project. The app exposes a simple controller under `src/main/java/com/example/startup/controller/HelloController.java`.

Prerequisites
- JDK 11 or newer
- Maven (or use the included `mvnw` wrapper)
- Docker (for container image builds)
- Helm & Kubernetes cluster (optional, for Helm deploys)
- Terraform (optional, for infrastructure provisioning)

Build and run locally

1. Build with the wrapper (recommended):

```bash
./startup/mvnw -f startup/ clean package -DskipTests
```

2. Run the generated jar:

```bash
java -jar startup/target/startup-0.0.1-SNAPSHOT.jar
```

3. By default the app listens on port `8080`. Visit `http://localhost:8080/` or the controller endpoint (e.g., `/hello`) to verify.

Docker

Build image from repository root (uses `startup/Dockerfile`):

```bash
docker build -t startup:latest ./startup
```

Run the container:

```bash
docker run --rm -p 8080:8080 startup:latest
```

The application should be reachable at `http://localhost:8080`.

Notes on image and Dockerfile
- The `startup/Dockerfile` is a simple build/runtime image for the Spring Boot jar. Adjust Java version and memory flags as needed for production.

Helm (optional)

- This repo includes a scaffolded chart at `startup-chart/` you can use to deploy the app to Kubernetes.
- Key values to override: `image.repository`, `image.tag`, `service.type`, `service.port`, and `replicaCount`.

Quick Helm commands

```bash
# Lint the chart
helm lint ./startup-chart

# Render templates locally (no cluster required)
helm template my-startup ./startup-chart

# Install to a cluster
helm install my-startup ./startup-chart

# Upgrade or install (idempotent)
helm upgrade --install my-startup ./startup-chart

# Override values (example: set image tag)
helm upgrade --install my-startup ./startup-chart --set image.tag=v1.2.3

# Use a custom values file
helm upgrade --install my-startup ./startup-chart -f ci/values.prod.yaml
```

Port-forwarding and access

```bash
# If Service is ClusterIP, forward local 8080 to the service
kubectl port-forward svc/$(helm get manifest my-startup | yq e '.items[] | select(.kind=="Service") | .metadata.name' -) 8080:8080

# Or use the NOTES provided by the chart after install:
helm get notes my-startup
```

Notes

- The chart contains `templates/deployment.yaml` and `templates/service.yaml` with probes enabled. Adjust `values.yaml` as needed before installing in production.
- To publish the image, build and push to your registry and set `image.repository` to the registry location (e.g. `ghcr.io/you/startup`).

Minikube — local live deploy

If you're using Minikube for local development you can build and deploy the chart directly to the cluster without pushing the image to a remote registry. Two common approaches:

Minikube Quick Start (short)

```bash
# start minikube (Docker driver recommended)
minikube start --driver=docker --cpus=2 --memory=4096

# build and load image into minikube (option A)
eval "$(minikube -p minikube docker-env)" && docker build -t startup:latest ./startup

# or build locally and load (option B)
docker build -t startup:latest ./startup && minikube image load startup:latest

# deploy the chart with the local values
helm upgrade --install my-startup ./startup-chart -f startup-chart/values.local.yaml --kube-context=minikube
```


1) Build inside Minikube's Docker daemon (recommended when developing locally)

```bash
# start minikube (if not already started)
minikube start

# configure your shell to use minikube's Docker daemon
eval "$(minikube -p minikube docker-env)"

# build the image so it's available to Minikube
docker build -t startup:latest ./startup

# deploy the chart using the local image
helm upgrade --install my-startup ./startup-chart -f startup-chart/values.local.yaml --kube-context=minikube
```

2) Build locally then load the image into Minikube (useful when you don't want to switch Docker env)

```bash
docker build -t startup:latest ./startup
minikube image load startup:latest
helm upgrade --install my-startup ./startup-chart -f startup-chart/values.local.yaml --kube-context=minikube
```

Verify and access

```bash
# Check pods and status
kubectl --context=minikube get pods -l app.kubernetes.io/instance=my-startup

# Port-forward (if ClusterIP) and open locally
kubectl --context=minikube port-forward svc/my-startup-startup 8080:8080

# Or use minikube to open the service (minikube will route to the service)
minikube service my-startup-startup --url
```

Notes
- If you prefer automation, you can use the included `scripts/deploy-local.sh --cluster-type minikube` which will build and load the image for you and run the Helm install.
- If you need an Ingress, enable it with `minikube addons enable ingress` and add an `ingress.yaml` template to the chart.
Terraform (optional)

- Terraform can be used to provision cloud resources (like a container registry, cluster, load balancer) and deploy the Helm chart using the Helm Provider.
- A minimal flow:

1. Push container image to a registry (Docker Hub, ECR, GCR, etc.).
2. Use Terraform to create a Kubernetes cluster or provision managed infra.
3. Use the `helm_release` resource (Terraform Helm provider) to install the chart.

Testing

Run unit tests with Maven:

```bash
./startup/mvnw -f startup/ test
```

Troubleshooting
- If port 8080 is in use, change `server.port` in `startup/src/main/resources/application.properties` or pass `--server.port=<port>` as a JVM arg.
- If the container fails to start, run it interactively to inspect logs: `docker run --rm -it startup:latest`.

Reset / Fresh start

If you already installed the app with Helm and want to start fresh, use one of the flows below.

Quick (uninstall release + remove images)

1. Inspect current releases and resources:

```zsh
helm list --all-namespaces
kubectl --context=minikube get all -l app.kubernetes.io/instance=my-startup -o wide
kubectl --context=minikube get pvc -l app.kubernetes.io/instance=my-startup || true
```

2. Uninstall the Helm release:

```zsh
helm uninstall my-startup --kube-context=minikube
```

3. Remove any leftover Kubernetes resources (if any remain):

```zsh
kubectl --context=minikube delete all -l app.kubernetes.io/instance=my-startup || true
kubectl --context=minikube delete pvc -l app.kubernetes.io/instance=my-startup || true
# if you used a custom namespace and want to delete it:
kubectl --context=minikube delete namespace <namespace> || true
```

4. Remove the image from Minikube (and optionally from local docker):

```zsh
# remove from minikube image store
minikube image rm startup:latest || true

# also remove local docker image if present
docker rmi startup:latest || true
docker rmi ghcr.io/<org>/startup:<sha> || true
docker rmi docker.io/<dockerhub_user>/startup:<sha> || true
```

Full (destroy Terraform state, recreate Minikube)

1. If Terraform managed the release, destroy it from the `terraform/` folder:

```zsh
cd terraform
terraform init
#terraform plan
terraform plan -var "image_repository=startup" -var "image_tag=latest"
terraform apply -var "image_repository=startup" -var "image_tag=latest"
terraform destroy -auto-approve -var="image_repository=startup" -var="image_tag=latest"
# optionally remove local state if you truly want to wipe it:
rm -rf .terraform *.tfstate* crash.log
cd ..
```

2. Delete and recreate the Minikube cluster:

```zsh
minikube delete
minikube start --driver=docker --cpus=2 --memory=4096
```

3. Rebuild and redeploy the app:

```zsh
# build jar
./startup/mvnw -f startup/ clean package -DskipTests

# build and load image
docker build -t startup:latest ./startup
minikube image load startup:latest

# deploy the chart
helm upgrade --install my-startup ./startup-chart -f startup-chart/values.local.yaml --kube-context=minikube
```

Verification commands

```zsh
helm list --all-namespaces
kubectl --context=minikube get all --all-namespaces
kubectl --context=minikube get pvc --all-namespaces
minikube image list
```

Next steps / ideas
- Add a Helm chart in `charts/` and an example `values.yaml`.
- Add Terraform examples that create a registry and deploy the chart.
- Add CI to build, test, and publish images.

License & Contact
- This repo is a small personal project. Feel free to reuse sections as needed. For questions, open an issue or contact the maintainer.



