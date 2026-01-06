output "region" {
  description = "The GCP region where resources are deployed."
  value       = var.region
}

output "kubernetes_cluster_name" {
  description = "The name of the GKE cluster."
  value       = google_container_cluster.primary.name
}

output "kubernetes_cluster_host" {
  description = "The endpoint for the GKE cluster."
  value       = google_container_cluster.primary.endpoint
}

output "artifact_repository_url" {
  description = "The URL of the Artifact Registry repository."
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.repo.repository_id}"
}

output "get_credentials_command" {
  description = "Command to configure kubectl to use this cluster."
  value       = "gcloud container clusters get-credentials ${google_container_cluster.primary.name} --region ${var.region} --project ${var.project_id}"
}