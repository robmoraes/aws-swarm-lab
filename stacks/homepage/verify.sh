#!/usr/bin/env bash
set -euo pipefail

PUBLIC_URL="${PUBLIC_URL:-https://carlosmoraesrodrigues.dev.br/}"

printf 'Requesting %s\n' "${PUBLIC_URL}"
curl --fail --silent --show-error --location --output /dev/null --write-out 'HTTP %{http_code}\n' "${PUBLIC_URL}"
