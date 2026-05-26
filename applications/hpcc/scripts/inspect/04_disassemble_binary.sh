#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

prepare_output_dir
require_docker
require_image
require_binary

log_info "Disassembling hpcc_riscv64 with objdump"

run_in_riscv64_container "
objdump -d '${BIN_REL}' > '${DISASM_REL}'
ls -lh '${DISASM_REL}'
"

log_info "Generated file"
echo "${DISASM_ABS}"