#!/usr/bin/env bash

set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM_DIR="${APP_DIR}/upstream"
HPCC_DIR="${UPSTREAM_DIR}/hpcc"

HPCC_REPO_URL="${HPCC_REPO_URL:-https://github.com/icl-utk-edu/hpcc.git}"
HPCC_REF="${HPCC_REF:-main}"

mkdir -p "${UPSTREAM_DIR}"

if [ ! -d "${HPCC_DIR}/.git" ]; then
    echo "Cloning HPCC from ${HPCC_REPO_URL}"
    git clone "${HPCC_REPO_URL}" "${HPCC_DIR}"
else
    echo "HPCC repository already exists. Fetching latest updates."
    git -C "${HPCC_DIR}" fetch --all --tags
fi

echo "Checking out HPCC ref: ${HPCC_REF}"
git -C "${HPCC_DIR}" checkout "${HPCC_REF}"

echo
echo "HPCC source is available at:"
echo "${HPCC_DIR}"

echo
echo "Current HPCC commit:"
git -C "${HPCC_DIR}" rev-parse --short HEAD