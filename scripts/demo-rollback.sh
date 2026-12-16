#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

demo_dir=$(mktemp -d)
cluster="rollback-${demo_dir##*.}"
cluster=${cluster,,}
export KUBECONFIG="$demo_dir/kubeconfig"
cleanup() {
  kind delete cluster --name "$cluster"
  rm -rf "$demo_dir"
}
trap cleanup EXIT
kind create cluster --name "$cluster" --kubeconfig "$KUBECONFIG" --wait 90s
docker build -t rollback-demo:local .
kind load docker-image rollback-demo:local --name "$cluster"

watch_demo() {
  kubectl get deployment,pods -l app=rollback-demo -o wide
}
kubectl apply -f examples/rollback/deployment.yaml
kubectl rollout status deployment/rollback-demo --timeout=90s
kubectl get pods -l app=rollback-demo -o wide
kubectl patch deployment/rollback-demo --type=strategic --patch='{"spec":{"template":{"spec":{"containers":[{"name":"app","readinessProbe":{"httpGet":{"path":"/missing","port":8000}}}]}}}}'
if kubectl rollout status deployment/rollback-demo --timeout=70s; then
  echo "Rollout unexpectedly succeeded with a broken readiness probe" >&2
  exit 1
fi
reason=$(kubectl get deployment rollback-demo -o 'jsonpath={.status.conditions[?(@.type=="Progressing")].reason}')
test "$reason" = "ProgressDeadlineExceeded"
test "$(kubectl get deployment rollback-demo -o 'jsonpath={.status.availableReplicas}')" = 1
watch_demo
kubectl rollout undo deployment/rollback-demo
kubectl rollout status deployment/rollback-demo --timeout=60s
ready_pod=$(kubectl get pods -l app=rollback-demo --field-selector=status.phase=Running   -o 'jsonpath={range .items[*]}{.metadata.name}{" "}{.status.conditions[?(@.type=="Ready")].status}{"\n"}{end}'   | awk '$2 == "True" { print $1; exit }')
test -n "$ready_pod"
kubectl exec "$ready_pod" -- python -c 'import json, urllib.request; response = json.load(urllib.request.urlopen("http://127.0.0.1:8000/health", timeout=5)); assert response == {"status": "OK"}, response; print(response)'
watch_demo
