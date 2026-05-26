#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

prepare_output_dir
require_file "${MAKEFILE_ABS}" "Generated RISC-V Makefile not found. Run build_riscv64_container.sh first"

OUT_FILE="${INSPECTION_DIR}/makefile_flags.txt"

log_info "Extracting relevant flags from Make.Linux_riscv64"

grep -E '^(ARCH|TOPdir|INCdir|BINdir|LIBdir|HPLlib|LAlib|HPL_OPTS|HPL_DEFS|CC|CCFLAGS|LINKER|LINKFLAGS)' \
    "${MAKEFILE_ABS}" | tee "${OUT_FILE}"

log_info "Generated file"
echo "${OUT_FILE}"