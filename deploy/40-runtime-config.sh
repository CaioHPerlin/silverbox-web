#!/bin/sh
set -eu
API_URL=${API_URL:-http://localhost:8000}
case "$API_URL" in
  *[!a-zA-Z0-9.:/-]*) echo 'API_URL must be an HTTP(S) origin without path or trailing slash' >&2; exit 1 ;;
esac
# Only origins with DNS/IPv4 hosts and optional ports; no JavaScript metacharacters.
if ! printf '%s' "$API_URL" | grep -Eq '^https?://[a-zA-Z0-9][a-zA-Z0-9.-]*(:[0-9]{1,5})?$'; then
  echo 'API_URL must be an HTTP(S) origin without path or trailing slash' >&2
  exit 1
fi
sandbox_links=
add_sandbox_link() {
  if [ -z "$2" ]; then
    return
  fi
  # Restrict to hosted Sandbox URLs and characters safe inside a JavaScript string.
  case "$2" in
    *[!a-zA-Z0-9:/._-]*) echo "Invalid Asaas Sandbox payment link for $1" >&2; exit 1 ;;
  esac
  if ! printf '%s' "$2" | grep -Eq '^https://sandbox[.]asaas[.]com/[A-Za-z0-9/_-]+$'; then
    echo "Invalid Asaas Sandbox payment link for $1" >&2
    exit 1
  fi
  sandbox_links="${sandbox_links}${sandbox_links:+,}\"$1\":\"$2\""
}

add_sandbox_link pro_month "${ASAAS_SANDBOX_PRO_MONTH_URL:-}"
add_sandbox_link pro_year "${ASAAS_SANDBOX_PRO_YEAR_URL:-}"
add_sandbox_link team_month "${ASAAS_SANDBOX_TEAM_MONTH_URL:-}"
add_sandbox_link team_year "${ASAAS_SANDBOX_TEAM_YEAR_URL:-}"
add_sandbox_link business_month "${ASAAS_SANDBOX_BUSINESS_MONTH_URL:-}"
add_sandbox_link business_year "${ASAAS_SANDBOX_BUSINESS_YEAR_URL:-}"
printf 'window.__SILVERBOX_CONFIG__ = {"apiUrl":"%s","sandboxPaymentLinks":{%s}};\n' \
  "$API_URL" "$sandbox_links" > /usr/share/nginx/html/runtime-config.js
