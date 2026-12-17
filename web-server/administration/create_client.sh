#!/bin/bash
#This script creates a new client.
set -euo pipefail

base="$(dirname "$(readlink -f "$0")")/.."
file="$base/versions.json"
name="${1:?usage: $0 <client_name>}"

command -v jq >/dev/null || { echo "jq required" >&2; exit 1; }
[[ "$name" =~ ^[A-Za-z0-9._-]+$ && "$name" != "." && "$name" != ".." ]] || { echo "invalid client name" >&2; exit 1; }

if jq -e --arg n "$name" 'has($n)' "$file" >/dev/null; then
    echo "client '$name' already exists" >&2
    exit 1
fi

mkdir -p -m 755 "$base/$name"

tmp=$(mktemp)
jq --arg n "$name" '.[$n] = {latest: "", total: 0}' "$file" > "$tmp" && chmod 644 "$tmp" && mv "$tmp" "$file"
