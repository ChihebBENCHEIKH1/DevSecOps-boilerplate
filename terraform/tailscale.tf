resource "kubernetes_namespace" "tailscale" {
  metadata {
    name = "tailscale"
  }
}

resource "helm_release" "tailscale_operator" {
  name             = "tailscale-operator"
  repository       = "https://pkgs.tailscale.com/helmcharts"
  chart            = "tailscale-operator"
  namespace        = kubernetes_namespace.tailscale.metadata[0].name
  create_namespace = false 

  set {
    name  = "oauth.clientId"
    value = var.TAILSCALE_CLIENT_ID
  }

  set {
    name  = "oauth.clientSecret"
    value = var.TAILSCALE_CLIENT_SECRET
  }

  set {
    name  = "operatorConfig.hostname"
    value = "gke-${var.project_id}-operator"
  }

  set {
    name  = "operatorConfig.logging"
    value = "info"
  }

  depends_on = [
    google_container_node_pool.primary_nodes,
    kubernetes_namespace.tailscale
  ]
}