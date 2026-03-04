#!/bin/bash
set -eo pipefail

echo "==> Preparing to deploy Kubernetes via Kubespray..."

# Define paths - Update KUBESPRAY_DIR to where you cloned kubespray
KUBESPRAY_DIR="${KUBESPRAY_DIR:-/opt/kubespray}"
INVENTORY_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../kubespray/inventory/prod" && pwd)"

if [ ! -d "$KUBESPRAY_DIR" ]; then
  echo "Error: Kubespray directory not found at $KUBESPRAY_DIR"
  echo "Please clone it or set KUBESPRAY_DIR environment variable."
  exit 1
fi

echo "Inventory directory: $INVENTORY_DIR"
echo "Starting ansible-playbook..."

cd "$KUBESPRAY_DIR"
ansible-playbook -i "$INVENTORY_DIR/inventory.ini" \
  --become --become-user=root \
  -e "@${INVENTORY_DIR}/group_vars/cluster.yml" \
  cluster.yml

echo "==> Deployment complete."
