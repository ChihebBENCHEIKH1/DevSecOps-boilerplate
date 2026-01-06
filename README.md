# GKE Hardened Reference Architecture (Production Baseline)

[![Infrastructure](https://img.shields.io/badge/Infrastructure-Terraform-blueviolet)](https://www.terraform.io/)
[![Orchestration](https://img.shields.io/badge/Orchestration-GKE-blue)](https://cloud.google.com/kubernetes-engine)
[![Security](https://img.shields.io/badge/Security-Falco%20%2B%20CrowdSec-green)](https://falco.org/)

This repository contains a production-grade, security-hardened deployment of a FastAPI application on **Google Kubernetes Engine (GKE)**. 

Originally developed as an AWS EKS boilerplate, this project represents a significant architectural evolution. I re-engineered the stack to leverage GCP-native performance features and eBPF-based security monitoring, moving beyond basic cloud setups into a specialized **Internal Developer Platform (IDP)**.

---

## 🏗 Architectural Evolution (AWS to GCP)

The transition from AWS to GCP involved a complete re-design of the networking and security layers to meet "Senior" infrastructure standards:

* **VPC-Native Networking:** I implemented GKE Alias IP ranges, moving away from overlay networks. This allows Pods to be natively routable within the VPC, improving latency and enabling direct integration with GCP Cloud Firewalls.
* **eBPF Runtime Security:** Since GCP’s **Container-Optimized OS (COS)** restricts traditional kernel modules, I refactored **Falco** to utilize the **eBPF driver**. This provides deep syscall visibility without compromising the host kernel.
* **Workload Identity:** Replaced long-lived IAM Access Keys with **GKE Workload Identity**. Kubernetes Service Accounts (KSA) are now bound to GCP IAM Roles, ensuring the application follows the principle of least privilege.
* **Cost-Optimized Logging:** Refactored the **Loki** storage backend to use **Google Cloud Storage (GCS)** instead of high-cost Persistent Disks, providing durable, infinite log retention at a fraction of the cost.

---

## 🛠 Tech Stack & Tools

| Layer | Tooling |
| :--- | :--- |
| **Cloud Provider** | Google Cloud Platform (GCP) |
| **Infrastructure** | Terraform (HCL) |
| **Orchestration** | GKE (Regional Cluster, VPC-Native) |
| **Security** | Falco (eBPF), CrowdSec, Kyverno Policy Engine |
| **Networking** | Cloudflare (WAF/DNS), Nginx Ingress, Tailscale VPN |
| **CI/CD** | GitHub Actions, Docker Buildx |
| **Monitoring** | Prometheus, Grafana, Loki (GCS-backed) |

---

## 🔐 Governance & Policy Enforcement

I utilized **Kyverno** as a Cluster Admission Controller to enforce organizational standards automatically:

* **Registry Lockdown:** Only images from my private **Google Artifact Registry** (`*-docker.pkg.dev`) are permitted.
* **Resource Quotas:** Mandatory CPU/Memory limits and health probes (Liveness/Readiness) for every pod.
* **Isolation:** Banned the use of the `default` namespace; enforced functional namespacing (`dev`, `prod`, `monitoring`).
* **Security Context:** Global ban on `privileged: true` containers and `NodePort` services to prevent unauthorized VPC exposure.

---

## 🚦 Environment Management

The repository is structured to manage environments via Terraform stages, ensuring no IP overlap for future peering.

* **Dev (`10.10.0.0/20`):** Single-replica testing, optimized for developer velocity.
* **Prod (`10.20.0.0/20`):** High-availability configuration with:
    * **Pod Anti-Affinity:** Ensuring replicas are spread across different physical nodes.
    * **Pod Disruption Budgets (PDB):** Protecting the app during GKE maintenance windows.
    * **Network Endpoint Groups (NEGs):** Direct Load Balancer-to-Pod routing for lower latency.

---

## ⚖️ Engineering Trade-offs

* **GKE Standard vs. Autopilot:** I chose GKE Standard to maintain full control over node configurations. Autopilot restricts the use of eBPF drivers and custom security contexts required by Falco and CrowdSec for deep-system monitoring.
* **Restricted Access:** All administrative dashboards (Grafana, Falco Sidekick) are restricted via **Tailscale VPN**. This ensures the management plane is never exposed to the public internet, even if a password is compromised.

---

## 📂 Repository Structure

```text
├── .github/workflows   # DAST Scans, Terraform Sync, and App Deployments
├── app/                # FastAPI Application & Pytest suite
├── k8s/                # Multi-environment manifests
│   ├── dev/            # ClusterIP, Readiness probes
│   └── prod/           # Anti-Affinity, PDBs, and HA config
├── terraform/          # Infrastructure as Code
│   ├── stages/         # Env-specific vars (dev.tfvars, prod.tfvars)
│   ├── assets/         # Kyverno YAMLs & Grafana dashboards
│   └── *.tf            # GKE, VPC, Security, and Monitoring modules
└── Makefile            # Local build and test orchestration
