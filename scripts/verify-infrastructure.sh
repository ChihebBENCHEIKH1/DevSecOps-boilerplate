#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false -input=false -lockfile=readonly -no-color
terraform -chdir=terraform validate -no-color

validate_manifests() {
  kubeconform -strict -summary -kubernetes-version 1.31.0 "$@"
}
validate_manifests k8s examples/rollback

invalid=$(mktemp)
trap 'rm -f "$invalid"' EXIT
sed 's/replicas: 1/replicas: "one"/' examples/rollback/deployment.yaml > "$invalid"
if validate_manifests < "$invalid"; then
  echo "Schema check accepted an invalid replicas field" >&2
  exit 1
fi
