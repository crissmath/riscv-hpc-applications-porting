#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

prepare_output_dir
require_docker
require_image
require_binary

log_info "Checking binary type with file"

file "${BIN_ABS}" | tee "${INSPECTION_DIR}/file.txt"

log_info "Checking ELF header with readelf"

run_in_riscv64_container "
readelf -h '${BIN_REL}' | tee '${INSPECTION_REL}/readelf_header.txt'
"

log_info "Generated files"
echo "${INSPECTION_DIR}/file.txt"
echo "${INSPECTION_DIR}/readelf_header.txt"