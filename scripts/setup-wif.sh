#!/usr/bin/env bash
# One-time setup: lets this GitHub repository deploy to Apigee without a key file.
# Usage: bash scripts/setup-wif.sh <github-owner>/<repo>
set -euo pipefail

REPO="${1:?Usage: bash scripts/setup-wif.sh <github-owner>/<repo>}"
PROJECT="${PROJECT:-apigee-test-2026-12-01}"
POOL="github"
PROVIDER="github-actions"
SA_NAME="apigee-deployer"
SA="$SA_NAME@$PROJECT.iam.gserviceaccount.com"

PROJECT_NUMBER=$(gcloud projects describe "$PROJECT" --format='value(projectNumber)')

gcloud services enable iamcredentials.googleapis.com sts.googleapis.com --project="$PROJECT"

gcloud iam service-accounts create "$SA_NAME" --project="$PROJECT" --display-name="Apigee CI deployer"

for role in roles/apigee.apiAdmin roles/apigee.environmentAdmin; do
  gcloud projects add-iam-policy-binding "$PROJECT" \
    --member="serviceAccount:$SA" --role="$role" --condition=None >/dev/null
done

gcloud iam workload-identity-pools create "$POOL" \
  --project="$PROJECT" --location=global --display-name="GitHub"

# Only the main branch of this one repository is accepted.
gcloud iam workload-identity-pools providers create-oidc "$PROVIDER" \
  --project="$PROJECT" --location=global --workload-identity-pool="$POOL" \
  --issuer-uri="https://token.actions.githubusercontent.com" \
  --attribute-mapping="google.subject=assertion.sub,attribute.repository=assertion.repository" \
  --attribute-condition="assertion.repository=='$REPO' && assertion.ref=='refs/heads/main'"

gcloud iam service-accounts add-iam-policy-binding "$SA" --project="$PROJECT" \
  --role="roles/iam.workloadIdentityUser" \
  --member="principalSet://iam.googleapis.com/projects/$PROJECT_NUMBER/locations/global/workloadIdentityPools/$POOL/attribute.repository/$REPO" >/dev/null

gh variable set WIF_PROVIDER -R "$REPO" \
  --body "projects/$PROJECT_NUMBER/locations/global/workloadIdentityPools/$POOL/providers/$PROVIDER"
gh variable set DEPLOY_SA -R "$REPO" --body "$SA"

echo "Done. $REPO (main) can now deploy as $SA."
