project_id   = "your-dev-project-id"
region       = "europe-west3"
project_name = "boilerplate-dev"
cluster_name = "boilerplate-dev"

vpc_name     = "dev-vpc"
subnet_cidr  = "10.10.0.0/20"
pod_cidr     = "10.11.0.0/14"
service_cidr = "10.12.0.0/20"

repository_name = "dev-app-repo"
dns_name        = "dev.boilerplate.example.com"

tailnet        = "tailcf97d7.ts.net"
slack_channel  = "#falco-dev-alerts"
slack_username = "falco-dev"
slack_icon     = "https://avatars.githubusercontent.com/u/42391047?s=200&v=4"

slack_alerts_channel  = "#app-dev-alerts"
slack_alerts_username = "app-dev-alerts"
slack_alerts_icon     = "https://avatars.githubusercontent.com/u/3380462?s=200&v=4"