#!/bin/bash
#This script deletes a client and its directory.
set -euo pipefail

base="$(dirname "$(readlink -f "$0")")/.."
file="$base/versions.json"

command -v jq >/dev/null || { echo "jq required" >&2; exit 1; }

client="${1:-}"
[ -n "$client" ] || read -rp "Client: " client

[[ "$client" =~ ^[A-Za-z0-9._-]+$ && "$client" != "." && "$client" != ".." ]] || { echo "invalid client name" >&2; exit 1; }
jq -e --arg c "$client" '.[$c] | type == "object"' "$file" >/dev/null 2>&1 || { echo "client '$client' not found" >&2; exit 1; }

rm -rf "${base:?}/${client:?}"

tmp=$(mktemp)
jq --arg c "$client" 'del(.[$c])' "$file" > "$tmp" && chmod 644 "$tmp" && mv "$tmp" "$file"
