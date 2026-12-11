# CI/CD & OIDC Pipeline (`.github/workflows/terraform-dev.yml`)

## Workflow Triggers & Scope

The Terraform Dev workflow runs on pull_request and push events targeting main, scoped via paths filters to:

- `environments/dev/**`
- `modules/**`
- `.github/workflows/terraform-dev.yml`

This ensures infrastructure checks only run when relevant Terraform or pipeline files change.

## Required Permissions & Configuration Variables

- **Workflow Permissions:**
  - contents: read — checkout repository code.
  - id-token: write — request an OIDC token from GitHub for GCP Workload Identity Federation.
  - pull-requests: write — create or update the automated terraform plan comment on Pull Requests.
- **GitHub Actions Variables (vars):**
  - `GCP_WORKLOAD_IDENTITY_PROVIDER` — full resource name of the WIF provider created during bootstrap.
  - `GCP_SERVICE_ACCOUNT_EMAIL` — email of the Terraform deployment Service Account.

## Pipeline Execution Stages

1. **Checkout & OIDC Authentication:** Uses actions/checkout@v4 and google-github-actions/auth@v2 to exchange the GitHub OIDC token for short-lived GCP credentials.
2. **Terraform Setup (1.9.8):** Installs Terraform via hashicorp/setup-terraform@v3 with `terraform_wrapper: false`.
3. **Formatting & Static Validation:** Runs `terraform fmt -check -recursive`, `terraform init`, and `terraform validate` inside `environments/dev`.
4. **Plan & PR Feedback Loop:**
  - Runs `terraform plan -no-color -out=tfplan | tee plan.txt with set -o pipefail` and `continue-on-error: true`.
  - Uses actions/github-script@v7 on Pull Requests to post (or update in place) a collapsible HCL plan comment (truncated at 60,000 characters if needed) so reviewers can inspect changes before merging.
  - Fails the job explicitly if `steps.plan.outcome == 'failure'`.
5. **Automated Apply on main:** When merged/pushed to main, executes `terraform apply -auto-approve -no-color tfplan`.

## Lockfile Governance Note

- Root executable directories `bootstrap/` and `environments/dev/`) track `.terraform.lock.hcl` in Git to record provider versions and hashes.
- `-lockfile=readonly` was omitted from terraform init in CI to avoid blocking PRs when new providers (such as hashicorp/random) are introduced across platforms; hardening lockfile checks via terraform providers lock is tracked as a future governance improvement.

Refer to issue [enforce deterministic Terraform provider lockfiles without developer friction]([https://github.com/colorisaw/gcp-terraform-modular-platform/issues/6#issue-6707505015](https://github.com/colorisaw/gcp-terraform-modular-platform/issues/6#issue-6707505015)) for details.

