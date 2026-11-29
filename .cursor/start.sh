#!/usr/bin/env bash
# Start Docker, then Minikube with the docker driver, and publish the proxy on :8080.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! sudo docker info >/dev/null 2>&1; then
  if ! sudo service docker start; then
    sudo dockerd >/tmp/dockerd.log 2>&1 &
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
    sudo tail -n 80 /tmp/dockerd.log 2>/dev/null || true
    exit 1
  fi
fi

if [ -S /var/run/docker.sock ]; then
  sudo chmod 666 /var/run/docker.sock
fi

# Docker Desktop locally and this Linux engine both use Minikube's docker driver.
# Inside a container, Minikube refuses the driver unless --force is set.
force=()
if [ -f /.dockerenv ] || grep -Eq 'docker|containerd|kubepods|/pod-' /proc/1/cgroup 2>/dev/null; then
  force+=(--force)
fi

minikube start --driver=docker --cpus=2 --memory=4096 "${force[@]}"

loaded="$(minikube image ls || true)"
for image in wordpress:7.1.5-php8.3-apache mysql:8.4 nginx:1.28-alpine; do
  if sudo docker image inspect "$image" >/dev/null 2>&1 && ! grep -Fq "$image" <<<"$loaded"; then
    minikube image load "$image"
  fi
done

kubectl apply -k k8s
kubectl -n wordpress rollout status deployment/db --timeout=300s
kubectl -n wordpress rollout status deployment/wordpress --timeout=300s
kubectl -n wordpress rollout status deployment/proxy --timeout=180s

if curl -fsS --max-time 2 http://127.0.0.1:8080/healthz >/dev/null 2>&1; then
  echo "Reverse proxy already listening on 127.0.0.1:8080"
  exit 0
fi

exec kubectl -n wordpress port-forward --address 127.0.0.1 svc/proxy 8080:80
