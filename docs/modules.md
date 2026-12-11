# Terraform Modules Reference

## 1. `modules/network/`

Provisions the private network foundation in `southamerica-east1`:

- **Custom VPC `google_compute_network`):** Creates `vpc-platform-dev` `auto_create_subnetworks = false`) for explicit IP and routing control.

- **Private Subnet `google_compute_subnetwork`):** Creates `snet-private-dev` for internal workloads.

- **Cloud Router & Cloud NAT `google_compute_router`, `google_compute_router_nat`):** Enables outbound internet access for private resources without assigning public IPs.

- **Serverless VPC Access Connector `google_vpc_access_connector`):** Creates `vpc-conn-dev` so Cloud Run can reach private VPC IP addresses.

- **Key Outputs:** `vpc_id`, `vpc_name`, `private_subnet_id`, `vpc_connector_id`.

## 2. `modules/security/`

Manages workload identity and secret storage without exposing plaintext credentials:

- **Runtime Service Account `google_service_account`):** Creates `sa-app-dev` for the Cloud Run container runtime.

- **Password Generation `random_password`):** Generates a strong random password for the PostgreSQL application user.

- **Secret Manager `google_secret_manager_secret`, `google_secret_manager_secret_version`):** Stores the generated password securely inside Secret Manager (omitting plaintext password outputs).

- **Scoped IAM `google_secret_manager_secret_iam_member`):** Grants `roles/secretmanager.secretAccessor` exclusively to `sa-app-dev`.

- **Key Outputs:** `app_service_account_email`, `db_password_secret_id`.

## 3. `modules/database/`

Provisions the managed PostgreSQL database tier:

- **Cloud SQL Instance `google_sql_database_instance`):** Creates `pg-platform-dev` running PostgreSQL with `tier = "db-f1-micro"` and `edition = "ENTERPRISE"` (explicitly set to prevent `ENTERPRISE_PLUS` tier validation errors) and `ipv4_enabled = false`.

- **Database & User `google_sql_database`, `google_sql_user`):** Creates `app_db` and `app_user` configured with the password stored in Secret Manager.

- **Key Outputs:** `private_ip_address`, `instance_name`.

## 4. `modules/compute/`

Deploys the serverless container workload on Cloud Run v2:

- **Cloud Run v2 Service `google_cloud_run_v2_service`):** Deploys `srv-platform-dev` in `southamerica-east1` running under `sa-app-dev`.

- **FinOps Scaling Controls:** Configures `min_instance_count = 0` (scale-to-zero when idle) and `max_instance_count = 2` (upper spend guardrail).

- **VPC & Secret Integration:** Attaches `vpc_connector_id` `egress = "PRIVATE_RANGES_ONLY"`), sets `APP_ENV`, `DB_HOST`, `DB_NAME`, and `DB_USER`, and mounts `DB_PASSWORD` directly from Secret Manager via `secret_key_ref` `version = "latest"`).

- **Access Control `google_cloud_run_v2_service_iam_member`):** Optionally binds `roles/run.invoker` to `allUsers` when `allow_unauthenticated = true` for testing and demonstrations.

- **Key Outputs:** `service_name`, `service_url`.


# Other References

## 1. `bootstrap/`

Creates the prerequisite foundation required before automated CI/CD runs can execute Terraform:

- **GCS Remote State Bucket:** Stores shared Terraform state `terraform.tfstate`) with state locking so local CLI and GitHub Actions remain synchronized.

- **Workload Identity Federation (Pool & OIDC Provider):** Establishes trust between GitHub Actions OIDC tokens and GCP.

- **CI/CD Service Account & IAM:** Grants Terraform deployment permissions to the federated identity.

## 2. `environments/dev/`

Composes all four modules into a cohesive environment:

- Passes `module.network.vpc_id` into `module.database`.

- Passes `module.network.vpc_connector_id`, `module.security.app_service_account_email`, `module.security.db_password_secret_id`, and `module.database.private_ip_address` into `module.compute`.

- Uses `terraform.tfvars.example` as a safe template for environment variables without committing sensitive local values.

