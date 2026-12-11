# FinOps & Operations Runbook

## Cost Drivers & Guardrails
While Cloud Run scales to zero (`min_instance_count = 0`) when idle, the following resources incur continuous hourly charges while provisioned:
- **Cloud SQL (`pg-platform-dev`):** `db-f1-micro` (`ENTERPRISE` edition) billed per hour while active.
- **Serverless VPC Access Connector (`vpc-conn-dev`):** Billed per instance-hour while active.
- **Cloud NAT (`google_compute_router_nat`):** Billed per gateway-hour and data processed.

> [!CAUTION]
> Always destroy `environments/dev` after completing testing or video demonstrations to preserve GCP credits and/or avoid unexpected charges.

## End-to-End Verification Steps

```bash
export GCP_PROJECT="vitrine-tf-platform-261127"
export GCP_REGION="southamerica-east1"
export SERVICE_NAME="srv-platform-dev"

export CLOUD_RUN_URL=$(gcloud run services describe "$SERVICE_NAME" \
  --project="$GCP_PROJECT" \
  --region="$GCP_REGION" \
  --format="value(status.url)")

curl -i -sS "$CLOUD_RUN_URL" | head -n 15
curl -w "\nHTTP Code: %{http_code} | Total time: %{time_total}s\n" -sS -o /dev/null "$CLOUD_RUN_URL"
```

## Environment Teardown (`terraform destroy`)
Because `deletion_protection` defaults to `true` on the Cloud Run service, disable it during teardown:

```bash
cd environments/dev
terraform init
terraform destroy -var="deletion_protection=false"
```

## Handling Service Networking Peering Retention (Error code 9)

GCP Service Networking (`servicenetworking.googleapis.com`) can occasionally retain an internal producer association (`FLOW_SN_DC_RESOURCE_PREVENTING_DELETE_CONNECTION`) for several minutes after `pg-platform-dev` is deleted, causing `google_service_networking_connection.private_vpc_connection` deletion to fail with `Error code 9`.

If this occurs after confirming no Cloud SQL instances remain:

### Verify no billable compute/database/NAT resources remain active

```bash
gcloud sql instances list --project=vitrine-tf-platform-261127
gcloud run services list --project=vitrine-tf-platform-261127 --region=southamerica-east1
gcloud compute networks vpc-connectors list --project=vitrine-tf-platform-261127 --region=southamerica-east1
gcloud compute routers nats list --project=vitrine-tf-platform-261127 --region=southamerica-east1
```

If only the lingering peering blocks state cleanup, remove the peering resource from Terraform state and complete teardown of remaining resources:

```bash
terraform state rm module.database.google_service_networking_connection.private_vpc_connection
terraform destroy -var="deletion_protection=false"
```
Refer to issue [prevent Service Networking Connection race condition during terraform destroy ](https://github.com/colorisaw/gcp-terraform-modular-platform/issues/13#issue-6924346038) for further detail.

## Re-Deploying via Automated CI

Because `bootstrap/` (GCS state bucket and WIF) persists across `environments/dev` teardowns, you can recreate the entire dev environment at any time by opening a PR that touches `environments/dev/**` or `modules/**` and merging it into main.
