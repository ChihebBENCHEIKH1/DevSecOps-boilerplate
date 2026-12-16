resource "google_storage_bucket" "loki_storage" {
  name          = "${var.project_id}-loki-data"
  location      = var.region
  force_destroy = true

  lifecycle_rule {
    condition { age = 30 }
    action { type = "Delete" }
  }
}

resource "kubernetes_namespace" "monitoring" {
  metadata { name = "monitoring" }
  depends_on = [google_container_node_pool.primary_nodes]
}

resource "helm_release" "prometheus_operator" {
  name       = "prometheus-operator"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = "monitoring"
  version    = "56.0.0"

  values = [
    yamlencode({
      grafana = {
        enabled       = true
        adminPassword = var.GRAFANA_ADMIN_PASSWORD
        sidecar = {
          datasources = { enabled = true, label = "grafana_datasource" }
          dashboards  = { enabled = true, label = "grafana_dashboard" }
        }
      }
      prometheus = {
        prometheusSpec = {
          retention = "10d"
          storageSpec = {
            volumeClaimTemplate = {
              spec = {
                storageClassName = "standard-rwo"
                resources        = { requests = { storage = "20Gi" } }
              }
            }
          }
        }
      }
    })
  ]
}

resource "helm_release" "loki" {
  name       = "loki"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "loki"
  namespace  = "monitoring"

  set {
    name  = "loki.storage.type"
    value = "gcs"
  }
  set {
    name  = "loki.storage.gcs.bucket_name"
    value = google_storage_bucket.loki_storage.name
  }

  depends_on = [google_storage_bucket.loki_storage]
}