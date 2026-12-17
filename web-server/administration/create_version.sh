#!/bin/bash
#This script create a version for a client and make it the latest or not.
set -euo pipefail

base="$(dirname "$(readlink -f "$0")")/.."
file="$base/versions.json"

command -v jq >/dev/null || { echo "jq required" >&2; exit 1; }

client="${1:-}"
version="${2:-}"
ans="${3:-}"
src="${4:-}"
desc="${5:-}"

if [ $# -lt 4 ]; then
    [ -n "$client" ] || read -rp "Client: " client
    [ -n "$version" ] || read -rp "Version number (ex: v0.1.2): " version
    [ -n "$ans" ] || read -rp "Make it latest? (true/false): " ans
    [ -n "$src" ] || read -rp "File path: " src
fi

desc="${desc:-$version}"

[[ "$client" =~ ^[A-Za-z0-9._-]+$ && "$client" != "." && "$client" != ".." ]] || { echo "invalid client name" >&2; exit 1; }
jq -e --arg c "$client" 'has($c)' "$file" >/dev/null || { echo "client '$client' not found" >&2; exit 1; }
[[ "$version" =~ ^[A-Za-z0-9._-]+$ && "$version" != "." && "$version" != ".." && "$version" != "latest" && "$version" != "total" ]] || { echo "invalid version" >&2; exit 1; }
if jq -e --arg c "$client" --arg v "$version" '.[$c] | has($v)' "$file" >/dev/null; then
    echo "version '$version' already exists" >&2
    exit 1
fi
[ -f "$src" ] || { echo "file '$src' not found" >&2; exit 1; }

case "${ans,,}" in
    true|y|yes|1) latest=true ;;
    *) latest=false ;;
esac

mkdir -p -m 755 "$base/$client/$version"
install -m 644 "$src" "$base/$client/$version/latest.jar"

tmp=$(mktemp)
jq --arg c "$client" --arg v "$version" --arg d "$desc" --argjson l "$latest" '
.[$c] |= (
    (with_entries(select(.key != "latest" and .key != "total")) + {($v): $d}) as $vs
    | $vs + {latest: (if $l then $v else .latest end), total: ($vs | length)}
)' "$file" > "$tmp" && chmod 644 "$tmp" && mv "$tmp" "$file"
