#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

env_file="${root_dir}/.env"
if [[ ! -f "${env_file}" ]]; then
  env_file="${root_dir}/.env.example"
fi
if [[ -f "${env_file}" ]]; then
  # Load defaults so the app can boot without manual env setup.
  set -a
  # shellcheck disable=SC1090
  source "${env_file}"
  set +a
fi

(
  cd "${root_dir}"
  ./gradlew bootRun
) &

(
  cd "${root_dir}/hello-frontend"
  npm run dev
) &

wait
