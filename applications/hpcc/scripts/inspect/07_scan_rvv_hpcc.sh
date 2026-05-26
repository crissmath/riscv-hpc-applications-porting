#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

prepare_output_dir
require_file "${DISASM_ABS}" "Disassembly file not found. Run 04_disassemble_binary.sh first"

OUT_FILE="${INSPECTION_DIR}/rvv_instructions_hpcc.txt"

log_info "Scanning RVV instructions in hpcc_riscv64"

grep -E '\b(vsetvli|vsetivli|vle[0-9]*\.v|vse[0-9]*\.v|vfmacc|vfmul|vfadd|vfred|vadd\.v|vmul\.v)\b' \
    "${DISASM_ABS}" > "${OUT_FILE}" || true

echo "RVV instruction lines in hpcc_riscv64:"
wc -l "${OUT_FILE}"

echo
echo "First matches:"
head -n 40 "${OUT_FILE}" || true

log_info "Generated file"
echo "${OUT_FILE}"