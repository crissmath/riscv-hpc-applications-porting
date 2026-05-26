#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

prepare_output_dir
require_file "${DISASM_ABS}" "Disassembly file not found. Run 04_disassemble_binary.sh first"

OUT_FILE="${INSPECTION_DIR}/instruction_summary.txt"

log_info "Generating instruction summary"

grep -oE '^ *[0-9a-f]+:[[:space:]]+[0-9a-f]+[[:space:]]+[a-zA-Z0-9_.]+' "${DISASM_ABS}" \
    | awk '{print $3}' \
    | sort \
    | uniq -c \
    | sort -nr \
    | tee "${OUT_FILE}"

log_info "Generated file"
echo "${OUT_FILE}"