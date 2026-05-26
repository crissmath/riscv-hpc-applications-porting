#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

prepare_output_dir
require_docker
require_image
require_binary

log_info "Checking dynamic dependencies with ldd"

run_in_riscv64_container "
ldd '${BIN_REL}' | tee '${INSPECTION_REL}/ldd.txt' || true
"

log_info "Generated file"
echo "${INSPECTION_DIR}/ldd.txt"