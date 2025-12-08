Terraform example: deploy the local Helm chart to Minikube
=====================================================

This example shows how to use Terraform's `helm` provider to install the local `startup-chart` into a Kubernetes cluster (useful for CI or to keep Helm releases in Terraform state).

Prerequisites
- Terraform 1.1+
- Minikube running and `kubectl` context set to the Minikube cluster
- The container image `startup:latest` built and loaded into Minikube (see commands below)

Quick start (local Minikube)

1. Build the image and load into Minikube (so the cluster can pull it):

```zsh
# from repo root
./startup/mvnw -f startup/ clean package -DskipTests
docker build -t startup:latest ./startup
minikube image load startup:latest
```

2. Initialize and apply Terraform (from `terraform/`):

```zsh
cd terraform
terraform init
terraform plan -var "image_repository=startup" -var "image_tag=latest"
terraform apply -var "image_repository=startup" -var "image_tag=latest"
```

Notes
- The `helm_release` points at the local chart `../startup-chart`.
- `values.override.yaml` provides minimal overrides; you can change values using `-var` or by editing that file.
- This example uses your local kubeconfig (defaults to `~/.kube/config`). To use a different kubeconfig, pass `-var 'kubeconfig_path=/path/to/config'`.

Cleanup

```zsh
cd terraform
terraform destroy -var "image_repository=startup" -var "image_tag=latest"
```
