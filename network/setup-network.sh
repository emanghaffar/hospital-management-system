#!/bin/bash
set -e

docker network inspect lahore-network >/dev/null 2>&1 ||
docker network create --subnet 10.10.10.0/24 lahore-network

docker network inspect karachi-network >/dev/null 2>&1 ||
docker network create --subnet 10.20.20.0/24 karachi-network

docker network inspect islamabad-network >/dev/null 2>&1 ||
docker network create --subnet 10.30.30.0/24 islamabad-network

docker pull nginx:alpine
docker pull busybox:1.37

docker rm -f hospital-gateway >/dev/null 2>&1 || true

docker run -d \
  --name hospital-gateway \
  --network k3d-hospital-cluster \
  -v "$(pwd)/network/gateway.conf:/etc/nginx/conf.d/default.conf:ro" \
  nginx:alpine

for site in lahore karachi islamabad; do
    docker network connect "$site-network" hospital-gateway
done

echo "Hospital branch networks configured"
