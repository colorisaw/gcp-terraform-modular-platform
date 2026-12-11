# Architecture Overview

## High-Level Topology

All platform resources are deployed in *`southamerica-east1` (São Paulo, Brazil)** within project *`vitrine-tf-platform-261127`** to minimize latency for Brazilian workloads and keep network, compute, and data tiers co-located.

- **GitHub Actions -> GCP (OIDC / WIF):** Workflows authenticate with short-lived OIDC tokens instead of static Service Account keys, running `plan` on pull requests and `apply` on pushes to `main`.

- **Bootstrap Foundation `bootstrap/`):** Provides the GCS remote state bucket and Workload Identity Federation pool/provider required before automated runs start.

- **Security Layer `modules/security/`):** Creates the runtime Service Account `sa-app-dev`) and stores the database password in Secret Manager, granting `roles/secretmanager.secretAccessor` only to the runtime identity.

- **Network Layer `modules/network/`):** Creates `vpc-platform-dev` `auto_create_subnetworks = false`), private subnet `snet-private-dev`, Cloud Router + Cloud NAT `google_compute_router_nat`), and Serverless VPC Access Connector `vpc-conn-dev`.

- **Database Layer `modules/database/`):** Provisions private Cloud SQL PostgreSQL instance `pg-platform-dev` `db-f1-micro`, `edition = "ENTERPRISE"`, `ipv4_enabled = false`) along with `app_db` and `app_user`.

- **Compute Layer `modules/compute/`):** Deploys Cloud Run v2 service `srv-platform-dev` `min_instance_count = 0`, `max_instance_count = 2`), routes private traffic through `vpc-conn-dev` `egress = "PRIVATE_RANGES_ONLY"`), and injects `DB_PASSWORD` via `secret_key_ref`.

## Key Architectural Decisions

### 1. Region Selection `southamerica-east1`)

- **Low Latency:** Co-locating the Cloud Run service, Serverless VPC Connector, and Cloud SQL instance in São Paulo minimizes round-trip latency for regional users and internal service-to-service traffic.

- **Data Residency:** Keeps application and database workloads inside Brazil.

### 2. Modular Composition `modules/*` + `environments/dev`)

- Modules are designed to be **self-contained**: they accept typed input variables `variables.tf`) and expose explicit outputs `outputs.tf`) without hardcoding references to sibling modules.

- Root environment configurations `environments/dev/main.tf`) act as the composition layer, wiring outputs from `network`, `security`, and `database` into `compute`.

### 3. Private Networking & Controlled Egress

- **Cloud SQL Isolation:** `pg-platform-dev` disables public IPv4 `ipv4_enabled = false`) and communicates strictly over private VPC networking.

- **Serverless VPC Access:** `vpc-conn-dev` bridges serverless Cloud Run instances into `snet-private-dev`, while `egress = "PRIVATE_RANGES_ONLY"` ensures only internal RFC1918 traffic traverses the connector.

- **Cloud NAT `google_compute_router_nat`):** Paired with Cloud Router to provide outbound internet connectivity for private network resources without exposing inbound public IP addresses.

### 4. Keyless CI/CD & Least Privilege

- **OIDC + Workload Identity Federation:** GitHub Actions mints short-lived OIDC tokens per job, which GCP validates via WIF to issue temporary credentials—eliminating static Service Account keys.

- **Dedicated Runtime Identity:** `srv-platform-dev` runs as `sa-app-dev` with `roles/secretmanager.secretAccessor` scoped strictly to the database secret, keeping credentials out of Terraform outputs and source control.

