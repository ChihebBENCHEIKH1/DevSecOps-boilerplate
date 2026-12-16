resource "google_compute_global_address" "ingress_ip" {
  name = "global-gke-ingress-ip"
}

resource "helm_release" "nginx-ingress-controller" {
  name             = "nginx-ingress-controller"
  repository       = "https://charts.bitnami.com/bitnami"
  chart            = "nginx-ingress-controller"
  namespace        = "nginx-ingress"
  create_namespace = true

  set {
    name  = "service.type"
    value = "ClusterIP"
  }

  set {
    name  = "controller.publishService.enabled"
    value = "true"
  }

  values = [
    file("./assets/crowdsec-ingress-nginx.yaml")
  ]

  depends_on = [helm_release.crowdsec]
}

resource "kubernetes_namespace" "dev" {
  metadata { name = "dev" }
}

resource "kubernetes_namespace" "prod" {
  metadata { name = "prod" }
}

resource "kubernetes_ingress_v1" "prod-ingress" {
  metadata {
    name      = "prod-ingress"
    namespace = "prod"
    annotations = {
      "kubernetes.io/ingress.global-static-ip-name" = google_compute_global_address.ingress_ip.name
      "networking.gke.io/managed-certificates"      = "google-managed-ssl-cert"
      "kubernetes.io/ingress.class"                 = "gce"
    }
  }

  spec {
    rule {
      host = var.dns_name
      http {
        path {
          path      = "/*"
          path_type = "ImplementationSpecific"
          backend {
            service {
              name = "app-service"
              port { number = 80 }
            }
          }
        }
      }
    }
  }
}