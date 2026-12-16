#!/usr/bin/env bash
# Issues short-lived signed launch tickets for every released/testing game.
#
# Usage:
#   HB_TICKET_PRIVATE_KEY_FILE=path/to/private.pem \
#   HB_TICKET_KEY_ID=hb-prod-2026-01 \
#   HB_LAUNCHER_VERSION=1.0.0 \
#   scripts/issue_tickets.sh [output_dir]
#
# Requirements: bash, openssl, standard POSIX tools (sed, tr, grep, mktemp).
# The private key is NEVER written to the repository. In GitHub Actions the
# workflow stores secrets.HB_TICKET_PRIVATE_KEY into a temporary file outside
# the checkout and passes its path via HB_TICKET_PRIVATE_KEY_FILE.
#
# Output: <output_dir>/<game_id>.ticket (default: system-github/tickets)
# Each file contains a single line: HB1.<payload_b64>.<signature_b64>

set -euo pipefail

SELF_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROOT_DIR="${HB_SYSTEM_DIR:-$SELF_DIR}"
OUTPUT_DIR="${1:-$ROOT_DIR/tickets}"
CATALOG="$ROOT_DIR/catalog.json"

PRIVATE_KEY_FILE="${HB_TICKET_PRIVATE_KEY_FILE:-}"
KEY_ID="${HB_TICKET_KEY_ID:-hb-prod-2026-01}"
LAUNCHER_VERSION="${HB_LAUNCHER_VERSION:-1.0.0}"
TTL_SECONDS="${HB_TICKET_TTL_SECONDS:-600}"
DEVICE_ID="${HB_TICKET_DEVICE_ID:-}"

if [ -z "$PRIVATE_KEY_FILE" ] || [ ! -f "$PRIVATE_KEY_FILE" ]; then
  echo "ERROR: HB_TICKET_PRIVATE_KEY_FILE is not set or does not exist." >&2
  exit 2
fi
if [ ! -f "$CATALOG" ]; then
  echo "ERROR: catalog.json not found at $CATALOG" >&2
  exit 2
fi
if ! command -v openssl >/dev/null 2>&1; then
  echo "ERROR: openssl is required." >&2
  exit 2
fi
if [ "$TTL_SECONDS" -lt 60 ] || [ "$TTL_SECONDS" -gt 86400 ]; then
  echo "ERROR: TTL must be between 60 and 86400 seconds (got $TTL_SECONDS)." >&2
  exit 2
fi

mkdir -p "$OUTPUT_DIR"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

b64url() {
  # Reads stdin, writes base64url without padding.
  openssl base64 -A | tr '+/' '-_' | tr -d '='
}

json_string() {
  # Minimal JSON string extraction for a flat top-level key using grep/sed.
  # Works for the compact, pretty-printed JSON files maintained in this repo.
  local file="$1" key="$2"
  tr -d '\r' < "$file" \
    | grep -m1 -E "\"$key\"[[:space:]]*:[[:space:]]*\"" \
    | sed -E "s/^.*\"$key\"[[:space:]]*:[[:space:]]*\"([^\"]*)\".*$/\1/" \
    || true
}

# Lists "game_id status metadata_url" for every catalog entry.
list_games() {
  tr -d '\r' < "$CATALOG" | tr '\n' ' ' \
    | grep -oE '\{[^{}]*"metadata_url"[^{}]*\}' \
    | while IFS= read -r entry; do
        local id status meta
        id="$(printf '%s' "$entry" | sed -E 's/^.*"id"[[:space:]]*:[[:space:]]*"([^"]+)".*$/\1/')"
        status="$(printf '%s' "$entry" | sed -E 's/^.*"status"[[:space:]]*:[[:space:]]*"([^"]+)".*$/\1/')"
        meta="$(printf '%s' "$entry" | sed -E 's/^.*"metadata_url"[[:space:]]*:[[:space:]]*"([^"]+)".*$/\1/')"
        printf '%s %s %s\n' "$id" "$status" "$meta"
      done
}

issued_at="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
expires_at="$(date -u -d "@$(( $(date -u +%s) + TTL_SECONDS ))" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null \
  || date -u -r "$(( $(date -u +%s) + TTL_SECONDS ))" +%Y-%m-%dT%H:%M:%SZ)"

count=0
while read -r game_id status metadata_url; do
  [ -n "$game_id" ] || continue
  case "$status" in
    released|testing) ;;
    *) continue ;;
  esac
  # Only installable games (published package) get a ticket.
  game_file="$ROOT_DIR/$metadata_url"
  if [ ! -f "$game_file" ]; then
    echo "WARN: metadata for $game_id not found ($game_file), skipping." >&2
    continue
  fi
  game_version="$(json_string "$game_file" "version")"
  if [ -z "$game_version" ]; then
    echo "WARN: version missing in $game_file, skipping." >&2
    continue
  fi
  # Only games with a published package can be installed and launched.
  download_url="$(json_string "$game_file" "download_url")"
  if [ -z "$download_url" ]; then
    echo "INFO: $game_id has no download_url, skipping ticket." >&2
    continue
  fi
  nonce="$(openssl rand -hex 16)"
  payload_file="$TMP_DIR/payload.json"
  # Compact payload with sorted keys. schema_version must be 1; device_id is
  # optional and only present when HB_TICKET_DEVICE_ID is set.
  {
    printf '{\n'
    if [ -n "$DEVICE_ID" ]; then
      printf '\t"device_id": "%s",\n' "$DEVICE_ID"
    fi
    printf '\t"expires_at": "%s",\n' "$expires_at"
    printf '\t"game_id": "%s",\n' "$game_id"
    printf '\t"game_version": "%s",\n' "$game_version"
    printf '\t"issued_at": "%s",\n' "$issued_at"
    printf '\t"key_id": "%s",\n' "$KEY_ID"
    printf '\t"launcher_version": "%s",\n' "$LAUNCHER_VERSION"
    printf '\t"nonce": "%s",\n' "$nonce"
    printf '\t"schema_version": 1\n'
    printf '}'
  } > "$payload_file"
  payload_b64="$(b64url < "$payload_file")"
  signed="HB1.$payload_b64"
  signature_b64="$(printf '%s' "$signed" | openssl dgst -sha256 -sign "$PRIVATE_KEY_FILE" | b64url)"
  if [ -z "$signature_b64" ]; then
    echo "ERROR: signing failed for $game_id." >&2
    exit 1
  fi
  ticket_file="$OUTPUT_DIR/$game_id.ticket"
  printf '%s.%s\n' "$signed" "$signature_b64" > "$ticket_file"
  echo "issued $game_id $game_version -> $ticket_file (expires $expires_at)"
  count=$((count + 1))
done < <(list_games)

if [ "$count" -eq 0 ]; then
  echo "No publishable games found; nothing to do." >&2
fi
echo "issued $count ticket(s)."
