#!/usr/bin/env bash
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

cd "${root_dir}/hello-frontend"

npm install
npm run build

static_dir="${root_dir}/src/main/resources/static"
rm -rf "${static_dir}"
mkdir -p "${static_dir}"
cp -R "${root_dir}/hello-frontend/dist/." "${static_dir}/"

echo "Frontend build copied to ${static_dir}"
