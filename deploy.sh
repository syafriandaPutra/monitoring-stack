#!/usr/bin/env bash
# Pemakaian:
#   ./deploy.sh            -> deploy / update stack
#   ./deploy.sh cleanup    -> hapus stack (rollback)
set -euo pipefail
cd "$(dirname "$0")"

# Pasang ansible + sshpass bila belum ada (Ubuntu)
if ! command -v ansible-playbook >/dev/null || ! command -v sshpass >/dev/null; then
  sudo apt-get update -qq
  sudo apt-get install -y ansible sshpass
fi

if [[ "${1:-}" == "cleanup" ]]; then
  ansible-playbook cleanup.yml
else
  ansible-playbook site.yml
fi
