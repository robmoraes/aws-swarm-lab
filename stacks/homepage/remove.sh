#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
TERRAFORM_DIR="${TERRAFORM_DIR:-${REPO_ROOT}/infrastructure/terraform}"
SSH_KEY="${SSH_KEY:-${HOME}/.ssh/carlos-swarm}"
SSH_USER="${SSH_USER:-ubuntu}"
STACK_NAME="${STACK_NAME:-homepage}"

MANAGER_HOST="${MANAGER_HOST:-$(terraform -chdir="${TERRAFORM_DIR}" output -json first_manager | jq -er '.public_ip')}"

printf 'Removing stack %s through %s@%s\n' "${STACK_NAME}" "${SSH_USER}" "${MANAGER_HOST}"
ssh -i "${SSH_KEY}" "${SSH_USER}@${MANAGER_HOST}" "sudo docker stack rm '${STACK_NAME}'"
