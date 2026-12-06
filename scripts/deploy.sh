#!/bin/bash
set -e

cd "$(dirname "$0")/.."

CLUSTER=hospital-cluster
NODE=k3d-hospital-cluster-server-0

k() {
    docker exec -i "$NODE" kubectl "$@"
}

if ! docker inspect "$NODE" >/dev/null 2>&1; then
    k3d cluster create "$CLUSTER" \
      --servers 1 \
      --agents 0 \
      --k3s-arg "--disable=traefik@server:0" \
      --k3s-arg "--disable=metrics-server@server:0"
elif [ "$(docker inspect -f '{{.State.Running}}' "$NODE")" != "true" ]; then
    k3d cluster start "$CLUSTER"
fi

k wait --for=condition=Ready node --all --timeout=300s

k apply -f - < kubernetes/namespace.yaml

if ! k get secret hospital-secret -n hospital >/dev/null 2>&1; then
    read -rsp "New database password: " DB_PASSWORD
    echo
    test -n "$DB_PASSWORD"
    k create secret generic hospital-secret \
      -n hospital \
      --from-literal=DB_PASSWORD="$DB_PASSWORD"
    unset DB_PASSWORD
fi

docker build -t hospital-app:v1 .

if ! docker exec "$NODE" crictl images | grep -q hospital-app; then
    k3d image import hospital-app:v1 -c "$CLUSTER"
fi

k apply -f - < kubernetes/postgres.yaml

k rollout status deployment/postgres \
  -n hospital --timeout=600s

k exec -i -n hospital deployment/postgres -- \
  psql -U hospital_admin -d hospital_db \
  -v ON_ERROR_STOP=1 < database/schema.sql

k apply -f - < kubernetes/hospital-app.yaml
k apply -f - < kubernetes/hospital-service.yaml

k rollout status deployment/hospital-app \
  -n hospital --timeout=300s

bash network/setup-network.sh

k get pods -n hospital
k get svc -n hospital
k get pvc -n hospital

echo "Hospital platform deployment completed"
