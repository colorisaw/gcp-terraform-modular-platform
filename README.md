# GCP Terraform Modular Platform `vitrine-tf-platform-261127`)

A modular, production-inspired Infrastructure as Code (IaC) platform on Google Cloud Platform `southamerica-east1`) built with Terraform and automated via GitHub Actions using keyless OpenID Connect (OIDC) / Workload Identity Federation (WIF) authentication.

## Project Purpose & Goals

- **Modular Infrastructure Design:** Decouple networking, security, database, and serverless compute into independent, reusable Terraform modules wired together per environment.

- **Keyless CI/CD Security:** Eliminate long-lived Service Account JSON keys by federating GitHub Actions workflows with GCP via OIDC and Workload Identity Federation.

- **Private-by-Default Connectivity:** Keep PostgreSQL isolated from the public internet `ipv4_enabled = false`) and route serverless traffic over private VPC networking.

- **Least-Privilege & Secret Hygiene:** Run workloads under dedicated Service Accounts and inject database credentials at runtime from Secret Manager rather than plaintext outputs or environment variables.

- **FinOps Discipline:** Optimize resource sizing `db-f1-micro` with `ENTERPRISE` edition, Cloud Run scale-to-zero `min_instance_count = 0`) and provide repeatable teardown workflows to protect GCP credits.

## Repository Structure

- `bootstrap/`: One-time setup for the GCS remote state bucket, WIF pool/provider, and deployment Service Account.

- `docs/`: Architecture overview, module documentation, CI/CD details, and FinOps runbook `architecture.md`, `modules.md`, `ci-cd.md`, `runbook-finops.md`).

- `environments/dev/`: Root Terraform composition for the `dev` environment.

- `modules/compute/`: Cloud Run v2 service, scaling limits, VPC egress, and Secret Manager injection.

- `modules/database/`: Private Cloud SQL PostgreSQL instance, database, and application user.

- `modules/network/`: Custom VPC, private subnet, Cloud Router/NAT, and Serverless VPC Access Connector.

- `modules/security/`: Dedicated runtime Service Account, Secret Manager secret, and scoped IAM bindings.

- `.github/workflows/terraform-dev.yml`: Automated `fmt`, `validate`, PR `plan` comment, and `main` `apply` pipeline.

  ### Directory tree
```bash
gcp-terraform-modular-platform/
├── README.md
├── docs/
│   ├── architecture.md
│   ├── modules.md
│   ├── ci-cd.md
│   └── runbook-finops.md
├── bootstrap/
├── modules/
│   ├── network/
│   ├── security/
│   ├── database/
│   └── compute/
└── environments/
    └── dev/
 ``` 

## Quickstart

1. **Bootstrap (one-time):** Provision the remote state GCS bucket and Workload Identity Federation resources in `bootstrap/`, then configure `GCP_WORKLOAD_IDENTITY_PROVIDER` and `GCP_SERVICE_ACCOUNT_EMAIL` in GitHub Actions Repository Variables.

2. **Configure Environment:** Copy `environments/dev/terraform.tfvars.example` to `environments/dev/terraform.tfvars` (for local runs) and adjust project/region variables as needed.

3. **Deploy via CI/CD:** Open a Pull Request targeting `main` to review the automated `terraform plan` comment, then merge to `main` to trigger `terraform apply`.

4. **Teardown (FinOps):** After testing or demos, run `terraform destroy -var="deletion_protection=false"` in `environments/dev/` to eliminate ongoing hourly charges.

## Documentation Index

- [Architecture Overview](./docs/architecture.md)

- [Terraform Modules Reference](./docs/modules.md)

- [CI/CD & OIDC Pipeline](./docs/ci-cd.md)

- [FinOps & Teardown Runbook](./docs/runbook-finops.md)

