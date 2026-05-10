#!/usr/bin/env bash
# VastuSetu — Generate Postman v2 collections from each gateway's OpenAPI spec.
#
# Requires:
#   - Node.js 20+
#   - npx openapi-to-postmanv2  (https://github.com/postmanlabs/openapi-to-postman)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
POSTMAN_DIR="${REPO_ROOT}/postman"
COLLECTIONS_DIR="${POSTMAN_DIR}/collections"
BACKEND_DIR="${REPO_ROOT}/backend"

mkdir -p "${COLLECTIONS_DIR}"

if ! command -v npx >/dev/null 2>&1; then
  echo "ERROR: npx not found. Install Node.js 20+ first." >&2
  exit 1
fi

echo "→ Generating Postman collections from OpenAPI specs..."
echo

GATEWAYS=(
  vs-user-gateway
  vs-authentication-gateway
  vs-property-gateway
  vs-navigation-gateway
  vs-payment-gateway
  vs-customer-service-gateway
  vs-reward-gateway
  vs-admin-gateway
  vs-admin-reporting-gateway
  vs-advertising-gateway
  vs-property-fetcher-job
)

PROCESSED=0
SKIPPED=0
FAILED=()

for GW in "${GATEWAYS[@]}"; do
  SPEC="${BACKEND_DIR}/${GW}/src/main/resources/api-spec/openapi.yaml"
  OUT="${COLLECTIONS_DIR}/${GW}.postman_collection.json"

  if [[ ! -f "$SPEC" ]]; then
    echo "  SKIP  ${GW}: ${SPEC} not found"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  if npx --yes openapi-to-postmanv2 -s "$SPEC" -o "$OUT" -p \
        --options '{"folderStrategy":"Tags","exampleParametersResolution":"Example","schemaFaker":true,"requestParametersResolution":"Example","stackLimit":15}' \
        > /dev/null 2>&1; then
    SIZE=$(wc -c < "$OUT")
    echo "  OK    ${GW} → $(basename "$OUT") (${SIZE} bytes)"
    PROCESSED=$((PROCESSED + 1))
  else
    echo "  FAIL  ${GW}: openapi-to-postmanv2 returned non-zero"
    FAILED+=("$GW")
  fi
done

echo
echo "Generated: ${PROCESSED}, skipped (no spec yet): ${SKIPPED}, failed: ${#FAILED[@]}"

if [[ ${#FAILED[@]} -gt 0 ]]; then
  echo
  echo "Failed gateways:"
  for f in "${FAILED[@]}"; do
    echo "  - $f"
  done
  exit 1
fi
