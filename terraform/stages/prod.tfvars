project_id   = "your-prod-project-id"
region       = "europe-west3"
project_name = "boilerplate-prod"
cluster_name = "boilerplate-prod"

vpc_name     = "prod-vpc"
subnet_cidr  = "10.20.0.0/20"
pod_cidr     = "10.24.0.0/14"
service_cidr = "10.28.0.0/20"

repository_name = "prod-app-repo"
dns_name        = "boilerplate.example.com"

tailnet        = "tailcf97d7.ts.net"
slack_channel  = "#falco-prod-alerts"
slack_username = "falco-prod"
slack_icon     = "https://avatars.githubusercontent.com/u/42391047?s=200&v=4"

slack_alerts_channel  = "#app-prod-alerts"
slack_alerts_username = "app-prod-alerts"
slack_alerts_icon     = "https://avatars.githubusercontent.com/u/3380462?s=200&v=4"