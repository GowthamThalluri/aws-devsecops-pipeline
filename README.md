Automated AWS DevSecOps & Observability Pipeline

An end-to-end automated CI/CD, DevSecOps, and observability pipeline built with Terraform, Docker, GitHub Actions, Trivy, Prometheus, and Grafana, tested inside a KodeKloud AWS sandbox.

Architecture Workflow

Show Code
Download diagram SVG

Tech Stack

• Cloud & Networking: AWS (Custom VPC, Public Subnet, Internet Gateway, Route Table, Security Groups, EC2, S3 Terraform State)
• Infrastructure as Code (IaC): Terraform (main.tf, variables.tf, backend.tf)
• CI/CD & Security: GitHub Actions & pinned Aqua Security Trivy (v0.35.0 commit SHA)
• Containerization: Docker (Single-stage python:3.11-slim image running as non-root appuser)
• Observability: prometheus-flask-exporter, Prometheus, and Grafana

Key Engineering Highlights

• Shift-Left DevSecOps: Enforced non-root container execution (appuser), pinned GitHub Actions to immutable commit SHAs, and gated Docker pushes behind Trivy critical CVE scans.
• Live Telemetry Stack: Deployed a bridged Docker network connecting the Flask API (/metrics), a Prometheus server scraping every 5 seconds, and an IP-restricted Grafana dashboard (MY_IP_CIDR).
• Stateful Sandbox Deployments: Separated build-and-scan (on push) from deploy (workflow_dispatch) with an S3 state backend so Terraform tracks resources cleanly during active KodeKloud sandbox sessions.

Proof of Work


1. Automated GitHub Actions Pipeline & Trivy Security Scan



2. AWS EC2 Infrastructure Provisioned via Terraform


3. Live Flask API & Scraped Prometheus Metrics in Grafana
