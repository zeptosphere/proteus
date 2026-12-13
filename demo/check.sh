#!/usr/bin/env bash
# Check that app.proteus is loaded and behaving. Usage:
#   ./check.sh [base-url] [api-key]
set -uo pipefail

BASE="${1:-http://127.0.0.1:5010}"
KEY="${2:-dev-key-123}"
SHIP="urn:dev:demo:shipment:8811"
LEDGER="urn:dev:demo:ledger"

say()  { printf '\n\033[1m%s\033[0m\n' "$1"; }
fail=0
expect() { # expect <what> <haystack> <needle>
  if printf '%s' "$2" | grep -q -- "$3"; then printf '  ok    %s\n' "$1"
  else printf '  FAIL  %s (expected %s)\n' "$1" "$3"; fail=$((fail+1)); fi
}

say "1. server is up"
root=$(curl -sf "$BASE/") || { echo "  FAIL  no answer from $BASE"; exit 1; }
printf '  %s\n' "$root"

say "2. objects are loaded"
graph=$(curl -sf "$BASE/objects")
expect "shipment present" "$graph" "$SHIP"
expect "carrier present"  "$graph" "urn:dev:demo:carrier:klm"
expect "ledger present"   "$graph" "$LEDGER"

say "3. the link was applied"
ship=$(curl -sf "$BASE/objects/$SHIP")
expect "shipment.carriedBy -> carrier" "$ship" "urn:dev:demo:carrier:klm"

say "4. the JS hook runs"
out=$(curl -sf -X POST "$BASE/objects/$SHIP/hooks/markStatus" \
      -H "X-API-Key: $KEY" -H "Content-Type: application/json" \
      -d '{"to":"in transit","at":"now"}')
printf '  %s\n' "$out"
expect "hook returned a status" "$out" "in transit"

say "5. an event reaches the subscriber"
curl -sf -X POST "$BASE/events" -H "X-API-Key: $KEY" -H "Content-Type: application/json" \
  -d '{"eventType":"Movement","payload":{"from":"LHR","to":"DXB"}}' >/dev/null
sleep 0.3
led=$(curl -sf "$BASE/objects/$LEDGER")
expect "ledger recorded LHR -> DXB" "$led" "LHR"
printf '  ledger: %s\n' "$(printf '%s' "$led" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("entries"))')"

say "6. the deployer's hooks are on the objects"
full=$(curl -sf "$BASE/objects/$SHIP?full=1")
expect "markStatus hook stored" "$full" "markStatus"

printf '\n'
if [ "$fail" -eq 0 ]; then echo "all checks passed"; else echo "$fail check(s) failed"; exit 1; fi
