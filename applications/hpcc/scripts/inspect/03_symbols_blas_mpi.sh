#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

prepare_output_dir
require_docker
require_image
require_binary

log_info "Scanning dynamic symbols related to BLAS, OpenBLAS, and MPI"

run_in_riscv64_container "
{
    echo '# nm -D'
    nm -D '${BIN_REL}' 2>/dev/null | grep -Ei 'dgemm|daxpy|dtrsm|blas|openblas|mpi' || true

    echo
    echo '# readelf -Ws'
    readelf -Ws '${BIN_REL}' 2>/dev/null | grep -Ei 'dgemm|daxpy|dtrsm|blas|openblas|mpi' || true
} | tee '${INSPECTION_REL}/symbols_blas_mpi.txt'
"

log_info "Generated file"
echo "${INSPECTION_DIR}/symbols_blas_mpi.txt"