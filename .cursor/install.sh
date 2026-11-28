#!/usr/bin/env bash
# Idempotent install: Docker engine (Minikube's docker driver), kubectl, minikube.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

export DEBIAN_FRONTEND=noninteractive
APT_OPTS=(-y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)

if ! command -v docker >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install "${APT_OPTS[@]}" ca-certificates curl gnupg
  sudo install -m 0755 -d /etc/apt/keyrings
  if [ ! -f /etc/apt/keyrings/docker.gpg ]; then
    curl --retry 3 --retry-delay 5 -fsSL https://download.docker.com/linux/ubuntu/gpg \
      | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  fi
  sudo chmod a+r /etc/apt/keyrings/docker.gpg
  . /etc/os-release
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" \
    | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt-get update
  sudo apt-get install "${APT_OPTS[@]}" \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin \
    fuse-overlayfs \
    iptables
fi

sudo apt-get update
sudo apt-get install "${APT_OPTS[@]}" ca-certificates curl conntrack socat

if [ -x /usr/sbin/iptables-legacy ]; then
  sudo update-alternatives --set iptables /usr/sbin/iptables-legacy
fi
if [ -x /usr/sbin/ip6tables-legacy ]; then
  sudo update-alternatives --set ip6tables /usr/sbin/ip6tables-legacy
fi

sudo mkdir -p /etc/docker
sudo tee /etc/docker/daemon.json >/dev/null <<'EOF'
{
  "storage-driver": "fuse-overlayfs",
  "cgroup-parent": "system.slice",
  "iptables": true,
  "ip6tables": false
}
EOF

sudo groupadd -f docker
sudo usermod -aG docker ubuntu

if ! sudo docker info >/dev/null 2>&1; then
  if ! sudo service docker start; then
    sudo dockerd >/tmp/dockerd-install.log 2>&1 &
  fi
  ready=0
  for _ in $(seq 1 45); do
    if sudo docker info >/dev/null 2>&1; then
      ready=1
      break
    fi
    sleep 1
  done
  if [ "$ready" -ne 1 ]; then
    echo "Docker daemon did not become ready" >&2
    sudo tail -n 80 /tmp/dockerd-install.log 2>/dev/null || true
    exit 1
  fi
fi

if [ -S /var/run/docker.sock ]; then
  sudo chmod 666 /var/run/docker.sock
fi

if ! command -v kubectl >/dev/null 2>&1; then
  kver="$(curl -fsSL https://dl.k8s.io/release/stable.txt)"
  curl -fsSL -o /tmp/kubectl "https://dl.k8s.io/release/${kver}/bin/linux/amd64/kubectl"
  sudo install -m 0755 /tmp/kubectl /usr/local/bin/kubectl
  rm -f /tmp/kubectl
fi

if ! command -v minikube >/dev/null 2>&1; then
  curl -fsSL -o /tmp/minikube https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
  sudo install -m 0755 /tmp/minikube /usr/local/bin/minikube
  rm -f /tmp/minikube
fi

kubectl version --client
minikube version
