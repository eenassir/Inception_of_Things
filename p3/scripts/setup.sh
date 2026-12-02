#!/bin/bash
set -euo pipefail

CLUSTER="iot-cluster"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Checking K3d cluster..."

if ! k3d cluster list | grep -q "^${CLUSTER}[[:space:]]"; then
    echo "Creating K3d cluster..."
    k3d cluster create "$CLUSTER" --agents 1 --wait
else
    echo "Cluster already exists. Starting it..."
    k3d cluster start "$CLUSTER" || true
fi

kubectl config use-context "k3d-${CLUSTER}"

echo "Waiting for Kubernetes nodes..."
kubectl wait --for=condition=Ready nodes --all --timeout=180s

echo "Creating namespaces..."
kubectl create namespace argocd \
    --dry-run=client -o yaml | kubectl apply -f -

kubectl create namespace dev \
    --dry-run=client -o yaml | kubectl apply -f -

echo "Installing Argo CD..."
kubectl apply -n argocd --server-side --force-conflicts \
    -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

echo "Waiting for Argo CD CRDs..."
kubectl wait --for=condition=Established \
    crd/applications.argoproj.io --timeout=120s

echo "Waiting for Argo CD deployments (first image pull can take several minutes)..."
kubectl wait --for=condition=Available deployment \
    --all -n argocd --timeout=900s

kubectl rollout status statefulset/argocd-application-controller \
    -n argocd --timeout=900s

echo "Applying Argo CD Application..."
kubectl apply -f "$SCRIPT_DIR/../confs/argocd-app.yml"

echo "===================================="
echo "Inception of Things - Part 3"
echo "Setup completed successfully!"
echo "===================================="
