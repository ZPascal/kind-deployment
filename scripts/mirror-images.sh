#!/usr/bin/env bash
# Mirrors the Docker Hub images used by this repo into ghcr.io/cloudfoundry/mirror so CI
# is not subject to Docker Hub pull rate limits. Requires `crane` (logged in to ghcr.io) and `yq`.
# Keep the list in sync with assets/values/*.yaml, helmfile.yaml.gotmpl and scripts/docker-compose-*.yaml.
set -euo pipefail

cd "$(dirname "$0")/.."
TARGET="${MIRROR_REGISTRY:-ghcr.io/cloudfoundry/mirror}"
ISTIO_VERSION=$(yq '.charts.istiod.version' versions.yaml)
NATS_VERSION=$(yq '.charts.nats.version' versions.yaml)

IMAGES=(
  "bitnamilegacy/minio:2025.7.23-debian-12-r3"
  "bitnamilegacy/postgresql:17.6.0-debian-12-r4"
  "bitnamilegacy/os-shell:12-debian-12-r51"
  "nats:${NATS_VERSION}-alpine"
  "natsio/nats-server-config-reloader:0.21.1"
  "istio/pilot:${ISTIO_VERSION}"
  "istio/proxyv2:${ISTIO_VERSION}"
  "erichough/nfs-server:latest"
  "kindest/node:v1.37.0"
  "nginx:alpine"
  "registry:3"
)

for image in "${IMAGES[@]}"; do
  # crane resolves unqualified names against docker.io; copy keeps the multi-arch index.
  src="index.docker.io/$( [[ "$image" == */* ]] || printf 'library/' )${image}"
  echo "Mirroring ${src} -> ${TARGET}/${image}"
  crane copy "${src}" "${TARGET}/${image}"
done
