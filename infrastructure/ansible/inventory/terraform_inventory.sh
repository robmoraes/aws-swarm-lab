#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
ENV_FILE="${ENV_FILE:-${REPO_ROOT}/.env}"
if [[ -f "${ENV_FILE}" && -z "${SSH_KEY:-}" ]]; then
  # shellcheck disable=SC1090
  source "${ENV_FILE}"
fi
SSH_KEY="${SSH_KEY:-${HOME}/.ssh/swarm-lab}"
TERRAFORM_DIR="$(cd "${SCRIPT_DIR}/../../terraform" && pwd)"

if [[ "${1:-}" == "--host" ]]; then
  printf '{}\n'
  exit 0
fi

outputs="$(terraform -chdir="${TERRAFORM_DIR}" output -json 2>/dev/null)" || {
  printf '%s\n' "Unable to read Terraform outputs. Run this inventory only after the manual Terraform apply." >&2
  exit 1
}

jq -e --arg ssh_key "${SSH_KEY}" '
  (.nodes.value // error("Terraform output nodes is missing")) as $nodes |
  {
    "_meta": {
      "hostvars": ($nodes | with_entries(
        .value = {
          "ansible_host": .value.public_ip,
          "private_ip": .value.private_ip,
          "swarm_role": .value.role,
          "aws_instance_id": .value.id,
          "aws_availability_zone": .value.az
        }
      ))
    },
    "all": {
      "children": ["managers", "workers", "swarm"],
      "vars": {
        "efs_id": (.efs_id.value // ""),
        "efs_dns_name": (.efs_dns_name.value // ""),
        "alb_dns_name": (.alb_dns_name.value // ""),
        "aws_region": (.region.value // "us-east-1"),
        "ansible_ssh_private_key_file": $ssh_key
      }
    },
    "managers": {
      "hosts": [$nodes | to_entries[] | select(.value.role == "manager") | .key]
    },
    "workers": {
      "hosts": [$nodes | to_entries[] | select(.value.role == "worker") | .key]
    },
    "swarm": {
      "children": ["managers", "workers"]
    }
  }
' <<<"${outputs}"
