#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p jcr-keys
if [ ! -s jcr-keys/master.key ]; then
  (umask 077; openssl rand -hex 32 | tr -d '\n' > jcr-keys/master.key)
fi
