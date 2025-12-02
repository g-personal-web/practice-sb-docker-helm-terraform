# practice-sb-docker-helm-terraform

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

- There is no chart included by default. To experiment, create a small Helm chart that deploys a Kubernetes `Deployment` and `Service` using the `startup:latest` image (or a registry-hosted image).
- Example quick-start:

```bash
helm create startup-chart
# update startup-chart/templates/deployment.yaml to use image "your-registry/startup:tag"
helm install my-startup ./startup-chart
```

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

Next steps / ideas
- Add a Helm chart in `charts/` and an example `values.yaml`.
- Add Terraform examples that create a registry and deploy the chart.
- Add CI to build, test, and publish images.

License & Contact
- This repo is a small personal project. Feel free to reuse sections as needed. For questions, open an issue or contact the maintainer.
