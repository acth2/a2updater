#!/bin/bash
#This script create a client so the server recognize your software.

set -euo pipefail
file="$(dirname "$(readlink -f "$0")")/../versions.json"
name="${1:?usage: $0 <client_name>}"

command -v jq >/dev/null || { echo "jq required" >&2; exit 1; }

if jq -e --arg n "$name" 'has($n)' "$file" >/dev/null; then
    echo "client '$name' already exists" >&2
    exit 1
fi

tmp=$(mktemp)
jq --arg n "$name" '.[$n] = {latest: "", total: 0}' "$file" > "$tmp" && mv "$tmp" "$file"
