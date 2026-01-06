resource "helm_release" "falco" {
  name             = "falco"
  repository       = "https://falcosecurity.github.io/charts"
  chart            = "falco"
  namespace        = "falco"
  create_namespace = true
  version          = "4.14.1"

  set {
    name  = "driver.kind"
    value = "ebpf" 
  }

  set {
    name  = "falcosidekick.enabled"
    value = "true"
  }

  set {
    name  = "falcosidekick.webui.enabled"
    value = "true"
  }

  set {
    name  = "falcosidekick.config.slack.webhookurl"
    value = var.SLACK_WEBHOOK
  }

  values = [
    yamlencode({
      falcosidekick = {
        config = {
          slack = {
            channel  = var.slack_channel
            username = var.slack_username
          }
        }
      }
    })
  ]

  depends_on = [google_container_node_pool.primary_nodes]
}

resource "kubernetes_namespace" "crowdsec" {
  metadata { name = "crowdsec" }
}

resource "random_password" "crowdsec_bouncer_key_value" {
  length           = 32
  special          = true
  override_special = "!@#$%&*()-_=+[]{}<>:?"
}

resource "kubernetes_secret" "crowdsec_bouncer_key" {
  metadata {
    name      = "crowdsec-bouncer-key"
    namespace = "crowdsec"
  }
  data = {
    BOUNCER_KEY_nginx = random_password.crowdsec_bouncer_key_value.result
  }
}

resource "helm_release" "crowdsec" {
  name       = "crowdsec"
  repository = "https://crowdsecurity.github.io/helm-charts"
  chart      = "crowdsec"
  namespace  = "crowdsec"
  version    = "0.13.0"

  values = [
    file("./assets/crowdsec-values.yaml")
  ]

  depends_on = [
    google_container_node_pool.primary_nodes,
    kubernetes_secret.crowdsec_bouncer_key
  ]
}