#!/bin/bash
#This script create a version for a client and make it the latest or not.

set -euo pipefail
file="versions.json"
command -v jq >/dev/null || { echo "jq required" >&2; exit 1; }

read -rp "Client: " client
jq -e --arg c "$client" 'has($c)' "$file" >/dev/null || { echo "client '$client' not found" >&2; exit 1; }

read -rp "Version number (ex: v0.1.2): " version
[[ -n "$version" && "$version" != "latest" && "$version" != "total" ]] || { echo "invalid version" >&2; exit 1; }
jq -e --arg c "$client" --arg v "$version" '.[$c] | has($v)' "$file" >/dev/null && { echo "version '$version' already exists" >&2; exit 1; }

read -rp "Version name: " name
name="${name:-$version}"

read -rp "Make it latest? (y/n): " ans
case "${ans,,}" in
    y|yes) latest=true ;;
    *) latest=false ;;
esac

tmp=$(mktemp)
jq --arg c "$client" --arg v "$version" --arg n "$name" --argjson l "$latest" '
.[$c] |= (
    (with_entries(select(.key != "latest" and .key != "total")) + {($v): $n}) as $vs
    | $vs + {latest: (if $l then $v else .latest end), total: ($vs | length)}
)' "$file" > "$tmp" && mv "$tmp" "$file"
