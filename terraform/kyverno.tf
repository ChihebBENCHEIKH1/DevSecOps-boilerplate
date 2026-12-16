resource "helm_release" "kyverno" {
  name             = "kyverno"
  repository       = "https://kyverno.github.io/kyverno/"
  chart            = "kyverno"
  namespace        = "kyverno"
  create_namespace = true
  version          = "3.3.3"

  set {
    name  = "admissionController.replicas"
    value = "3"
  }

  depends_on = [google_container_node_pool.primary_nodes]
}

resource "kubectl_manifest" "restrict_container_registry" {
  yaml_body  = <<YAML
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: restrict-to-gcp-registry
spec:
  validationFailureAction: enforce
  background: false
  rules:
    - name: restrict-gcp-registry
      match:
        any:
        - resources:
            kinds: ["Pod"]
            namespaces: ["dev", "prod"]
      validate:
        message: "Images must come from the project's Google Artifact Registry."
        pattern:
          spec:
            containers:
              - image: "${var.region}-docker.pkg.dev/${var.project_id}/*"
YAML
  depends_on = [helm_release.kyverno]
}

resource "kubectl_manifest" "disallow_lb_service" {
  yaml_body  = <<YAML
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: disallow-loadbalancer-service
spec:
  validationFailureAction: enforce
  rules:
    - name: check-service-type
      match:
        any:
        - resources:
            kinds: ["Service"]
            namespaces: ["dev", "prod"]
      validate:
        message: "Service type LoadBalancer is forbidden. Use Ingress instead."
        pattern:
          spec:
            type: "!LoadBalancer"
YAML
  depends_on = [helm_release.kyverno]
}