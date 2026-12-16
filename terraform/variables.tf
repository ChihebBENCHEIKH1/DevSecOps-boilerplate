variable "project_id" {
  description = "The GCP Project ID (unique across Google Cloud)."
  type        = string
}

variable "region" {
  description = "GCP Region (e.g., europe-west3 for Frankfurt)."
  type        = string
  default     = "europe-west3"
}

variable "project_name" {
  description = "Human-readable name of the project used for naming resources."
  type        = string
  default     = "boilerplate"
}

variable "vpc_name" {
  description = "The name of the VPC network."
  type        = string
  default     = "devsecops-vpc"
}

variable "subnet_cidr" {
  description = "Primary CIDR range for GKE Nodes."
  type        = string
  default     = "10.0.0.0/20"
}

variable "pod_cidr" {
  description = "Secondary CIDR range for GKE Pods (Alias IP)."
  type        = string
  default     = "10.4.0.0/14"
}

variable "service_cidr" {
  description = "Secondary CIDR range for GKE Services (Alias IP)."
  type        = string
  default     = "10.8.0.0/20"
}

variable "repository_name" {
  description = "The ID of the Artifact Registry repository."
  type        = string
}

variable "dns_name" {
  description = "Base DNS name for the application."
  type        = string
}

variable "GRAFANA_ADMIN_PASSWORD" {
  type      = string
  sensitive = true
}
variable "CLOUDFLARE_TOKEN" {
  type      = string
  sensitive = true
}
variable "CLOUDFLARE_API_TOKEN" {
  type      = string
  sensitive = true
}
variable "TAILSCALE_CLIENT_SECRET" {
  type      = string
  sensitive = true
}
variable "CROWDSEC_ENROLL_KEY" {
  type      = string
  sensitive = true
}
variable "SLACK_WEBHOOK" {
  type      = string
  sensitive = true
}

variable "CLOUDFLARE_ZONE_ID" { type = string }
variable "CLOUDFLARE_EMAIL" { type = string }

variable "slack_channel" {
  type    = string
  default = "#alerts-security"
}
variable "slack_username" {
  type    = string
  default = "Falco-Bot"
}
variable "slack_icon" {
  type    = string
  default = ":wolf:"
}
variable "tailnet" {
  type        = string
  description = "Tailscale Tailnet name (e.g., example.ts.net)"
}

variable "cluster_name" {
  type        = string
  description = "Name of the GKE cluster."
}


variable "TAILSCALE_CLIENT_ID" {
  type      = string
  sensitive = true
}
