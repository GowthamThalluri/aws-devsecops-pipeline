# Automated AWS DevSecOps & Observability Pipeline

An end-to-end automated CI/CD and DevSecOps pipeline that provisions custom AWS cloud infrastructure from scratch, scans container images for vulnerabilities, deploys a containerized microservice automatically, and exposes live observability metrics.

## Architecture Workflow

```text
[Developer Push] 
       │
       ▼
[GitHub Actions CI/CD]
  ├── 1. Trivy IaC Scan (Terraform & Dockerfile misconfigurations)
  ├── 2. Docker Build (Python Flask REST API + Prometheus Exporter)
  ├── 3. Trivy Image Scan (Blocks build on CRITICAL CVEs)
  ├── 4. Push Hardened Image to Docker Hub
  └── 5. Terraform Apply (Provisions AWS VPC, Subnet, IGW, SG & EC2)
             │
             ▼
      [AWS EC2 Instance]
        ├── Container 1: Flask Microservice (:5000 & /metrics)
        └── Container 2: Grafana Observability Dashboard (:3000)
```

## Tech Stack
* **Cloud & Networking:** AWS (Custom VPC, Public Subnet, Internet Gateway, Route Tables, Security Groups, EC2)
* **Infrastructure as Code (IaC):** Terraform
* **CI/CD Automation:** GitHub Actions
* **Containerization:** Docker (Multi-stage slim image running as non-root user)
* **DevSecOps Security:** Aqua Security Trivy (IaC & Container Vulnerability Scanning)
* **Observability:** Prometheus Flask Exporter & Grafana

## Key Engineering Highlights
* **Zero-Click Infrastructure:** Entire AWS networking stack and EC2 bootstrap (`user_data`) defined declaratively in Terraform.
* **Shift-Left Security:** Automated Trivy scanning gates deployments against critical container vulnerabilities and enforces non-root container execution.
* **Live Telemetry:** Application exposes `/metrics` endpoint alongside a containerized Grafana dashboard on port `3000`.

## Proof of Work

![Screenshot 1](<screenshots/Screenshot 2026-12-16 224820.png>)

![Screenshot 2](<screenshots/Screenshot 2026-12-16 225412.png>)

![Screenshot 3](<screenshots/Screenshot 2026-12-16 225501.png>)

![Screenshot 4](<screenshots/Screenshot 2026-12-16 225609.png>)

![Screenshot 5](<screenshots/Screenshot 2026-12-16 225930.png>)

## Real-World Challenges & Troubleshooting
* **Git Large File Rejection (`.terraform/` binaries):** Initial push failed due to the 776 MB AWS provider binary exceeding GitHub's 100 MB limit. Resolved by purging cached provider binaries from Git history and enforcing a strict Terraform `.gitignore`.
* **Container Hardening:** Configured a dedicated non-root `appuser` inside the Dockerfile to eliminate root-privilege risks during Trivy security audits.
