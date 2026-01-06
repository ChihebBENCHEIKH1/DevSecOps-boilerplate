terraform {
  backend "gcs" {
    bucket = "devsecops-state-prod"
    prefix = "terraform/state"
  }
}