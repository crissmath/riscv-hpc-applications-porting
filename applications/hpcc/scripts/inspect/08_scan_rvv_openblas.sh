#!/usr/bin/env bash

set -euo pipefail

# Scan the OpenBLAS library inside the riscv64 container.
# The goal is to check whether the OpenBLAS library contains visible RVV instructions.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/00_common.sh"

prepare_output_dir
require_docker
require_image

OUTPUT_FILE_REL="${INSPECTION_REL}/rvv_instructions_openblas.txt"
OUTPUT_FILE_ABS="${REPO_ROOT}/${OUTPUT_FILE_REL}"

OPENBLAS_INFO_REL="${INSPECTION_REL}/openblas_library.txt"
OPENBLAS_INFO_ABS="${REPO_ROOT}/${OPENBLAS_INFO_REL}"

log_info "Scanning RVV instructions in OpenBLAS"

# Create the files on the host first.
# This makes the expected files exist even if no RVV instructions are found.
: > "${OUTPUT_FILE_ABS}"
: > "${OPENBLAS_INFO_ABS}"

docker run --rm \
    --platform "linux/${ARCH}" \
    -v "${REPO_ROOT}:/work/repo" \
    -w /work/repo \
    -e OUTPUT_FILE="/work/repo/${OUTPUT_FILE_REL}" \
    -e OPENBLAS_INFO="/work/repo/${OPENBLAS_INFO_REL}" \
    "${IMAGE_NAME}" \
    bash -lc '
        set -euo pipefail

        echo "Container architecture:"
        uname -m

        echo
        echo "Searching OpenBLAS library..."

        OPENBLAS_PATH="$(ldconfig -p | grep -E "libopenblas.*\.so" | head -n 1 | awk "{print \$NF}")"

        if [ -z "${OPENBLAS_PATH}" ]; then
            echo "OpenBLAS library not found through ldconfig." | tee "${OPENBLAS_INFO}"
            exit 0
        fi

        echo "OpenBLAS path: ${OPENBLAS_PATH}" | tee "${OPENBLAS_INFO}"

        echo
        echo "Scanning OpenBLAS disassembly for RVV instructions..."

        objdump -d "${OPENBLAS_PATH}" \
            | grep -E "\b(vsetvli|vsetivli|vle[0-9]*\.v|vse[0-9]*\.v|vfmacc|vfmul|vfadd|vfred|vadd\.v|vmul\.v)\b" \
            > "${OUTPUT_FILE}" || true

        echo
        echo "RVV instruction lines in OpenBLAS:"
        wc -l "${OUTPUT_FILE}"

        echo
        echo "First matches:"
        head -n 40 "${OUTPUT_FILE}" || true
    '

log_info "Generated files"
echo "${OPENBLAS_INFO_ABS}"
echo "${OUTPUT_FILE_ABS}"

echo
echo "OpenBLAS info:"
cat "${OPENBLAS_INFO_ABS}"

echo
echo "RVV instruction line count:"
wc -l "${OUTPUT_FILE_ABS}"