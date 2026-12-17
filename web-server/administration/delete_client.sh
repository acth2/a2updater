#!/bin/bash
#This script deletes a client.
set -euo pipefail

file="$(dirname "$(readlink -f "$0")")/../versions.json"

command -v jq >/dev/null || { echo "jq required" >&2; exit 1; }

client="${1:-}"
[ -n "$client" ] || read -rp "Client: " client

jq -e --arg c "$client" '.[$c] | type == "object"' "$file" >/dev/null 2>&1 || { echo "client '$client' not found" >&2; exit 1; }

tmp=$(mktemp)
jq --arg c "$client" 'del(.[$c])' "$file" > "$tmp" && mv "$tmp" "$file"
