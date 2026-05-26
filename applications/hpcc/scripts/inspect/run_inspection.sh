#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

log_info "Starting HPCC riscv64 binary inspection"

bash "${SCRIPT_DIR}/01_file_readelf.sh"
bash "${SCRIPT_DIR}/02_dynamic_dependencies.sh"
bash "${SCRIPT_DIR}/03_symbols_blas_mpi.sh"
bash "${SCRIPT_DIR}/09_makefile_flags.sh"
bash "${SCRIPT_DIR}/04_disassemble_binary.sh"
bash "${SCRIPT_DIR}/05_instruction_summary.sh"
bash "${SCRIPT_DIR}/06_scan_fp64.sh"
bash "${SCRIPT_DIR}/07_scan_rvv_hpcc.sh"
bash "${SCRIPT_DIR}/08_scan_rvv_openblas.sh"

log_info "Inspection completed"

echo "Inspection directory:"
echo "${INSPECTION_DIR}"

echo
echo "Generated files:"
find "${INSPECTION_DIR}" -maxdepth 1 -type f | sort