#!/bin/bash
set -e
sudo apt-get update
sudo apt-get install -y curl ca-certificates git docker.io

if ! command -v kubectl >/dev/null; then
  curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
  sudo install -m 0755 kubectl /usr/local/bin/kubectl && rm kubectl
fi

if ! command -v k3d >/dev/null; then
  curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
fi

sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
echo "Log out and back in (or run: newgrp docker) before using docker without sudo."
