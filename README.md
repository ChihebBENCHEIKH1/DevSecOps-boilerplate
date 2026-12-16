# FastAPI on GKE

[![Infrastructure](https://img.shields.io/badge/Infrastructure-Terraform-blueviolet)](https://www.terraform.io/)
[![Orchestration](https://img.shields.io/badge/Orchestration-GKE-blue)](https://cloud.google.com/kubernetes-engine)
[![Security](https://img.shields.io/badge/Security-Falco%20%2B%20CrowdSec-green)](https://falco.org/)

This reference configuration provisions regional GKE with VPC-native networking and Workload Identity. Terraform also describes the Artifact Registry, ingress, Kubernetes policies and monitoring.

## Verify the configuration

Run `scripts/verify-infrastructure.sh` with Terraform 1.12.2 and kubeconform 0.7.0. Initialization downloads providers and skips the GCS backend. The script validates the configuration and Kubernetes manifests without cloud credentials. It also confirms that an invalid deployment is rejected.

```text
Google Cloud project
  VPC with pod and service IP ranges
    GKE cluster
      FastAPI pods and ClusterIP service
  Artifact Registry for the FastAPI image
```

An actual deployment needs project billing and API access, the registry image, a GCS state bucket, DNS setup, and the integrations declared in `terraform/variables.tf`. Check cluster capacity, ingress, registry storage and log retention when estimating cost. Review the existing ECR resources and remote state before planning a migration.

## Reproduce a rollout failure

Run `scripts/demo-rollback.sh` with Docker, kind and kubectl. The script creates an isolated cluster, loads the FastAPI image, and checks the healthy rollout. It then breaks the readiness path, checks that the old replica stays available, and rolls back. It verifies `/health` on the recovered pod and deletes the cluster. The GitHub Actions workflow runs these steps and saves the log. This exercise uses kind. GKE routing and managed services require a separate deployment test.

In a local run on Kubernetes 1.35.0, the broken rollout exceeded its 35-second progress deadline while the previous replica stayed ready. After the rollback, the restored deployment served `{"status":"OK"}` on `/health`.

## Design choices

| Area | Configuration |
| --- | --- |
| Network | Separate VPC secondary ranges for pods and services. Private nodes use Cloud NAT for outbound traffic. |
| Identity | The cluster defines a Workload Identity pool. Review service-account bindings before attaching a workload to Google Cloud APIs. |
| Updates | The development deployment has two replicas. The production example has three replicas, preferred pod anti-affinity and a disruption budget. |
| Ingress | The production service opts into a GKE network endpoint group. Confirm the DNS target, ingress address and TLS configuration in the target project. |
| Runtime policy | Terraform installs Kyverno and defines registry and service-type rules. Additional policy manifests under `terraform/policies/` can be evaluated separately. |
| Monitoring | Prometheus retains metrics for ten days. The Loki object bucket has a 30-day lifecycle policy. |

`terraform/stages/` contains example values. Existing ECR resources stay declared while their state is reviewed. Keep the local verification workflow separate from the workflows that provision infrastructure.
