#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

export $(cat "${root_dir}/.env" | xargs)

(
  cd "${root_dir}"
  ./gradlew bootRun
) &

(
  cd "${root_dir}/hello-frontend"
  npm run dev
) &

wait
