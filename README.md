# FastAPI on GKE with Terraform and a Kubernetes rollback lab

[![Infrastructure](https://img.shields.io/badge/Infrastructure-Terraform-blueviolet)](https://www.terraform.io/)
[![Orchestration](https://img.shields.io/badge/Orchestration-GKE-blue)](https://cloud.google.com/kubernetes-engine)
[![Security](https://img.shields.io/badge/Security-Falco%20%2B%20CrowdSec-green)](https://falco.org/)

This reference configuration provisions regional GKE with VPC-native networking and Workload Identity. Terraform also describes the Artifact Registry, ingress, Kubernetes policies and monitoring.

## Reproduce a rollout failure and rollback

Run from this repository with Docker, [kind](https://kind.sigs.k8s.io/), and
`kubectl`. The lab uses an isolated local Kubernetes cluster and requires
no cloud credentials.

```sh
bash scripts/demo-rollback.sh
```

| Step | Expected result |
| --- | --- |
| Deploy FastAPI | The deployment becomes ready. |
| Break the readiness probe | Kubernetes reports `ProgressDeadlineExceeded`. One replica stays available. |
| Roll back | The restored pod returns `{"status":"OK"}` from `/health`. |

The script checks each result and removes the cluster on exit. The
[verification workflow](.github/workflows/verify-reference.yml) runs the
lab and saves its log. The local result was verified on Kubernetes 1.35.0.
GKE routing and managed services require a separate deployment test.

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
