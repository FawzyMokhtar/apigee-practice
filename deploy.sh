#!/usr/bin/env bash
set -euo pipefail

ORG="${ORG:-apigee-test-2026-12-01}"
ENV="${ENV:-eval}"
APIGEE_TOKEN="${APIGEE_TOKEN:-$(gcloud auth print-access-token)}"

# shared flow first, because the proxy depends on it
apigeecli sharedflows create bundle -n shared-flow-security -f sharedflows/shared-flow-security/sharedflowbundle -o "$ORG" -t "$APIGEE_TOKEN"
apigeecli sharedflows deploy -n shared-flow-security -e "$ENV" -o "$ORG" -t "$APIGEE_TOKEN" --ovr --wait

apigeecli apis create bundle -n mock-oauth -f proxies/mock-oauth/apiproxy -o "$ORG" -t "$APIGEE_TOKEN"
apigeecli apis deploy -n mock-oauth -e "$ENV" -o "$ORG" -t "$APIGEE_TOKEN" --ovr --wait
