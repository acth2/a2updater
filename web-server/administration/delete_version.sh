#!/bin/bash
#This script deletes a version from a client and its directory.
set -euo pipefail

base="$(dirname "$(readlink -f "$0")")/.."
file="$base/versions.json"

command -v jq >/dev/null || { echo "jq required" >&2; exit 1; }

client="${1:-}"
version="${2:-}"

if [ $# -lt 2 ]; then
    [ -n "$client" ] || read -rp "Client: " client
    [ -n "$version" ] || read -rp "Version number (ex: v0.1.2): " version
fi

[[ "$client" =~ ^[A-Za-z0-9._-]+$ && "$client" != "." && "$client" != ".." ]] || { echo "invalid client name" >&2; exit 1; }
[[ "$version" =~ ^[A-Za-z0-9._-]+$ && "$version" != "." && "$version" != ".." && "$version" != "latest" && "$version" != "total" ]] || { echo "invalid version" >&2; exit 1; }
jq -e --arg c "$client" '.[$c] | type == "object"' "$file" >/dev/null 2>&1 || { echo "client '$client' not found" >&2; exit 1; }
jq -e --arg c "$client" --arg v "$version" '.[$c] | has($v)' "$file" >/dev/null || { echo "version '$version' not found" >&2; exit 1; }

rm -rf "${base:?}/${client:?}/${version:?}"

tmp=$(mktemp)
jq --arg c "$client" --arg v "$version" '
.[$c] |= (
    del(.[$v])
    | with_entries(select(.key != "latest" and .key != "total")) as $vs
    | $vs + {latest: (if .latest == $v then "" else .latest end), total: ($vs | length)}
)' "$file" > "$tmp" && chmod 644 "$tmp" && mv "$tmp" "$file"
