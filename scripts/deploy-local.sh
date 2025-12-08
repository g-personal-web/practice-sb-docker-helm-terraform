#!/usr/bin/env bash
set -euo pipefail

# scripts/deploy-local.sh
# Build the Docker image locally, load it into a local Kubernetes cluster (kind/minikube/docker-desktop),
# and deploy the packaged Helm chart using the local image.
#
# Usage:
#   ./scripts/deploy-local.sh [--image myrepo/startup:tag] [--cluster-type kind|minikube|docker-desktop|remote] [--kube-context CONTEXT]
#
# For 'remote' cluster-type you must push the image to a registry first.

IMAGE="startup:latest"
CLUSTER_TYPE="docker-desktop"
KUBE_CONTEXT=""
RELEASE="my-startup"
CHART_DIR="./startup-chart"

print_usage(){
  cat <<EOF
Usage: $0 [--image IMAGE] [--cluster-type kind|minikube|docker-desktop|remote] [--kube-context CONTEXT]

Builds the Docker image and deploys the Helm chart to a single cluster.

Examples:
  # Default: build local image and deploy to docker-desktop cluster
  ./scripts/deploy-local.sh

  # Build custom image and target kind cluster (cluster name 'kind' by default)
  ./scripts/deploy-local.sh --image myrepo/startup:dev --cluster-type kind

  # When using a remote cluster, push image to registry first and use --cluster-type remote
  ./scripts/deploy-local.sh --image ghcr.io/you/startup:v1 --cluster-type remote --kube-context=prod
EOF
}

while [[ ${#} -gt 0 ]]; do
  case "$1" in
    --image)
      IMAGE="$2"; shift 2;;
    --cluster-type)
      CLUSTER_TYPE="$2"; shift 2;;
    --kube-context)
      KUBE_CONTEXT="$2"; shift 2;;
    -h|--help)
      print_usage; exit 0;;
    *)
      echo "Unknown arg: $1"; print_usage; exit 1;;
  esac
done

echo "Building image: $IMAGE"
docker build -t "$IMAGE" ./startup

case "$CLUSTER_TYPE" in
  docker-desktop)
    echo "Using docker-desktop: Kubernetes shares the Docker daemon; image is available to the cluster.";
    ;;
  kind)
    if ! command -v kind >/dev/null 2>&1; then
      echo "kind CLI not found. Install https://kind.sigs.k8s.io/" >&2; exit 2
    fi
    # Default kind cluster name is 'kind'; user can adjust as needed
    KIND_CLUSTER_NAME=${KIND_CLUSTER_NAME:-kind}
    echo "Loading image into kind cluster '$KIND_CLUSTER_NAME'..."
    kind load docker-image --name "$KIND_CLUSTER_NAME" "$IMAGE"
    ;;
  minikube)
    if ! command -v minikube >/dev/null 2>&1; then
      echo "minikube CLI not found. Install https://minikube.sigs.k8s.io/" >&2; exit 2
    fi
    echo "Loading image into minikube..."
    minikube image load "$IMAGE"
    ;;
  remote)
    echo "Remote cluster selected. Ensure image '$IMAGE' is pushed to a registry accessible by the cluster.";
    echo "Run: docker push <your-registry>/$IMAGE";
    ;;
  *)
    echo "Unsupported cluster type: $CLUSTER_TYPE"; exit 1;;
esac

# Build helm install args
HELM_ARGS=("upgrade" "--install" "$RELEASE" "$CHART_DIR")
if [[ -n "$KUBE_CONTEXT" ]]; then
  HELM_ARGS+=("--kube-context" "$KUBE_CONTEXT")
fi

# Set image repository/tag for the chart (split IMAGE into repo and tag)
if [[ "$IMAGE" == *":"* ]]; then
  REPO="${IMAGE%%:*}"
  TAG="${IMAGE##*:}"
else
  REPO="$IMAGE"
  TAG="latest"
fi

HELM_ARGS+=("--set" "image.repository=${REPO%:*}" "--set" "image.tag=${TAG}" "--set" "replicaCount=1")

echo "Deploying Helm chart with: ${HELM_ARGS[*]}"
helm "${HELM_ARGS[@]}"

echo "Deployment requested. Check status with: helm status $RELEASE ${KUBE_CONTEXT:+--kube-context $KUBE_CONTEXT}"
echo "Check pods: kubectl ${KUBE_CONTEXT:+--context $KUBE_CONTEXT} get pods -l app.kubernetes.io/instance=$RELEASE"
