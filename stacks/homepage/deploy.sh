#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
ENV_FILE="${ENV_FILE:-${REPO_ROOT}/.env}"
if [[ -f "${ENV_FILE}" && -z "${SSH_KEY:-}" ]]; then
  # shellcheck disable=SC1090
  source "${ENV_FILE}"
fi
TERRAFORM_DIR="${TERRAFORM_DIR:-${REPO_ROOT}/infrastructure/terraform}"
SSH_KEY="${SSH_KEY:-${HOME}/.ssh/swarm-lab}"
SSH_USER="${SSH_USER:-ubuntu}"
STACK_NAME="${STACK_NAME:-homepage}"
REMOTE_DIR="${REMOTE_DIR:-/opt/carlos-swarm/stacks/homepage}"

command -v terraform >/dev/null
command -v jq >/dev/null
command -v ssh >/dev/null
command -v tar >/dev/null

if [[ ! -r "${SSH_KEY}" ]]; then
  printf 'SSH key not found or unreadable: %s\n' "${SSH_KEY}" >&2
  exit 1
fi

MANAGER_HOST="${MANAGER_HOST:-$(terraform -chdir="${TERRAFORM_DIR}" output -json first_manager | jq -er '.public_ip')}"

printf 'Deploying stack %s through %s@%s\n' "${STACK_NAME}" "${SSH_USER}" "${MANAGER_HOST}"

tar -C "${SCRIPT_DIR}" -czf - docker-stack.yml nginx |
  ssh -i "${SSH_KEY}" "${SSH_USER}@${MANAGER_HOST}" \
    "sudo install -d -m 0755 '${REMOTE_DIR}' && sudo tar -xzf - -C '${REMOTE_DIR}' && cd '${REMOTE_DIR}' && sudo docker stack deploy --detach=false --compose-file docker-stack.yml '${STACK_NAME}'"

printf 'Deployment requested. Check rollout with: %s/status.sh\n' "${SCRIPT_DIR}"
