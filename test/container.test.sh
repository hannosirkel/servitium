#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
dockerfile="$repo_root/Dockerfile"
# Renovate moves the base image; the contract is its shape, not its version.
# Both stages build on one Node.js slim image, pinned by digest.
mapfile -t from_lines < <(grep '^FROM ' "$dockerfile")
[[ "${#from_lines[@]}" -eq 2 ]]
[[ "$(head -n 1 "$dockerfile")" == "${from_lines[0]}" ]]
[[ "${from_lines[0]}" == "${from_lines[1]}" ]]
[[ "${from_lines[0]}" =~ ^FROM\ node:[0-9]+\.[0-9]+\.[0-9]+-bookworm-slim@sha256:[0-9a-f]{64}$ ]]
grep -qx 'USER 10001:10001' "$dockerfile"
grep -qx 'EXPOSE 8099' "$dockerfile"
grep -q 'CMD \["node", "src/server.js"\]' "$dockerfile"
grep -Fqx 'RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx' "$dockerfile"

echo "container contract tests passed"
