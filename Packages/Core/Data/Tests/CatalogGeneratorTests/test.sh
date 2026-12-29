#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/../.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
swiftc Tools/CatalogGenerator/main.swift -o "$work/generate"
input="$work/catalog.json"
output="$work/CatalogRelease.swift"
digest=0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef

generate() {
    printf '{"bytes":%s,"sha256":"%s","sizes":%s}\n' "$1" "$2" "$3" > "$input"
    "$work/generate" "$input" "$output"
}

reject() {
    local field="$1"
    shift
    if generate "$@" 2>"$work/error"; then
        echo "Unexpected success for $field" >&2
        exit 1
    fi
    grep -Fq "error: catalog.json: $field" "$work/error"
}

generate 99 "$digest" '[12,34]'
grep -Fq 'bytes: 99,' "$output"
grep -Fq "sha256: \"$digest\"" "$output"
grep -Fq 'sizes: [12, 34]' "$output"
generate 101 "$digest" '[1]'
grep -Fq 'bytes: 101,' "$output"
reject bytes 0 "$digest" '[1]'
reject sha256 1 short '[1]'
reject sha256 1 "g$(echo "$digest" | cut -c2-)" '[1]'
reject sizes 1 "$digest" '[]'
reject 'sizes[1]' 1 "$digest" '[1,0]'
reject 'sizes[1]' 1 "$digest" '[9223372036854775806,1]'
generate 1 "$digest" '[92233720368547758]'
reject sizes 1 "$digest" '[92233720368547758,1]'
reject '' 1 "$digest" 'invalid'
echo "Catalog generator checks passed"
