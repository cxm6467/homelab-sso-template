#!/usr/bin/env bats
# Integration tests for add-social-login.sh
# Skips credential-dependent assertions when vars are unset.

DOMAIN="${DOMAIN:-YOUR_DOMAIN}"
AUTHENTIK_URL="${AUTHENTIK_URL:-https://auth.${DOMAIN}}"
HOMELAB_ENV="${HOMELAB_ENV:-/opt/homelab/.env}"

skip_unless_env() {
  local var="$1"
  local val="${!var:-}"
  if [[ -z "$val" ]]; then
    val=$(grep "^${var}=" "$HOMELAB_ENV" 2>/dev/null | cut -d= -f2- || true)
  fi
  [[ -z "$val" ]] && skip "requires $var to be set"
}

ak_sources() {
  local token="${AUTHENTIK_TOKEN:-$(grep '^AUTHENTIK_TOKEN=' "$HOMELAB_ENV" 2>/dev/null | cut -d= -f2-)}"
  curl -sf "$AUTHENTIK_URL/api/v3/sources/oauth/" \
    -H "Authorization: Bearer $token"
}

# ── API reachability ──────────────────────────────────────────────────────────

@test "authentik: /api/v3/sources/oauth/ endpoint responds" {
  skip_unless_env AUTHENTIK_TOKEN
  run bash -c 'curl -sf -o /dev/null -w "%{http_code}" \
    -H "Authorization: Bearer '"${AUTHENTIK_TOKEN}"'" \
    "'"$AUTHENTIK_URL"'/api/v3/sources/oauth/"'
  [ "$status" -eq 0 ]
  [ "$output" = "200" ]
}
