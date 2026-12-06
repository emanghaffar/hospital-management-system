#!/bin/bash
set -e

for site in lahore karachi islamabad; do
    echo "Testing $site branch"

    docker run --rm \
      --network "$site-network" \
      busybox:1.37 \
      wget -qO- http://hospital-gateway/

    echo
    echo "$site connectivity test passed"
done

docker exec k3d-hospital-cluster-server-0 \
kubectl get deployments -n hospital

echo "All platform connectivity tests completed"
