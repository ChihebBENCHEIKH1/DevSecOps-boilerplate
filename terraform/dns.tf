resource "google_compute_address" "ingress_ip" {
  name   = "nginx-ingress-ip"
  region = var.region
}

resource "cloudflare_record" "app" {
  zone_id = var.CLOUDFLARE_ZONE_ID
  name    = var.dns_name
  # Point to the static IP reserved below
  content = google_compute_address.ingress_ip.address
  type    = "A" 
  proxied = true

  depends_on = [google_compute_address.ingress_ip]
}