#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

prepare_output_dir
require_file "${DISASM_ABS}" "Disassembly file not found. Run 04_disassemble_binary.sh first"

OUT_FILE="${INSPECTION_DIR}/fp64_instructions.txt"

log_info "Scanning FP64 instructions in hpcc_riscv64"

grep -E '\b(fld|fsd|fadd\.d|fsub\.d|fmul\.d|fdiv\.d|fmadd\.d|fmsub\.d|fnmadd\.d|fnmsub\.d)\b' \
    "${DISASM_ABS}" > "${OUT_FILE}" || true

echo "FP64 instruction lines:"
wc -l "${OUT_FILE}"

echo
echo "First matches:"
head -n 40 "${OUT_FILE}" || true

log_info "Generated file"
echo "${OUT_FILE}"