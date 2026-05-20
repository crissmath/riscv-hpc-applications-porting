#!/usr/bin/env bash

set -euo pipefail

ARCH="riscv64"
IMAGE_NAME="hpcc-${ARCH}-builder"

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd "${APP_DIR}/../.." && pwd)"

BIN_REL="applications/hpcc/build/${ARCH}/hpcc_${ARCH}"
INPUT_REL="applications/hpcc/configs/hpccinf.small.txt"
RUN_DIR_REL="applications/hpcc/build/${ARCH}/run"

RUN_DIR="${REPO_ROOT}/${RUN_DIR_REL}"
REPORT_DIR="${APP_DIR}/reports"
REPORT_JSON="${REPORT_DIR}/hpcc_${ARCH}_qemu_report.json"

NP="${NP:-1}"
RUN_TIMEOUT="${RUN_TIMEOUT:-900}"

log_info() { echo -e "\n[\e[34mINFO\e[0m] $1"; }
log_err()  { echo -e "\n[\e[31mERROR\e[0m] $1" >&2; exit 1; }

if ! command -v docker >/dev/null 2>&1; then
    log_err "Docker is required for this step."
fi

if ! docker image inspect "${IMAGE_NAME}" >/dev/null 2>&1; then
    log_err "Docker image not found: ${IMAGE_NAME}. Run: bash applications/hpcc/scripts/build_riscv64_container.sh"
fi

if [ ! -x "${REPO_ROOT}/${BIN_REL}" ]; then
    log_err "RISC-V HPCC binary not found: ${REPO_ROOT}/${BIN_REL}"
fi

if [ ! -f "${REPO_ROOT}/${INPUT_REL}" ]; then
    log_err "HPCC input file not found: ${REPO_ROOT}/${INPUT_REL}"
fi

mkdir -p "${RUN_DIR}"
mkdir -p "${REPORT_DIR}"

log_info "Running HPCC riscv64 binary inside riscv64 container..."
echo "NP=${NP}"
echo "RUN_TIMEOUT=${RUN_TIMEOUT}s"
echo "RUN_DIR=${RUN_DIR}"

docker run --rm \
    --platform "linux/${ARCH}" \
    -v "${REPO_ROOT}:/work/repo" \
    -w /work/repo \
    -e NP="${NP}" \
    -e RUN_TIMEOUT="${RUN_TIMEOUT}" \
    -e BIN_REL="${BIN_REL}" \
    -e INPUT_REL="${INPUT_REL}" \
    -e RUN_DIR_REL="${RUN_DIR_REL}" \
    -e OMPI_ALLOW_RUN_AS_ROOT=1 \
    -e OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1 \
    "${IMAGE_NAME}" \
    bash -lc '
        set -euo pipefail

        BIN="/work/repo/${BIN_REL}"
        INPUT_SRC="/work/repo/${INPUT_REL}"
        RUN_DIR="/work/repo/${RUN_DIR_REL}"

        mkdir -p "${RUN_DIR}"

        cp "${INPUT_SRC}" "${RUN_DIR}/hpccinf.txt"
        rm -f "${RUN_DIR}/hpccoutf.txt"
        rm -f "${RUN_DIR}/riscv64.stdout"
        rm -f "${RUN_DIR}/riscv64.stderr"

        echo ">> Container architecture:"
        uname -m

        echo ">> Binary:"
        file "${BIN}"

        echo ">> Dynamic dependencies:"
        ldd "${BIN}" || true

        echo ">> Running HPCC with mpirun -np ${NP}"

        cd "${RUN_DIR}"

        if ! timeout "${RUN_TIMEOUT}" mpirun --allow-run-as-root -np "${NP}" "${BIN}" \
            > riscv64.stdout \
            2> riscv64.stderr
        then
            echo "ERROR: HPCC riscv64 run failed or timed out."
            echo
            echo "STDOUT tail:"
            tail -n 80 riscv64.stdout || true
            echo
            echo "STDERR tail:"
            tail -n 80 riscv64.stderr || true
            exit 1
        fi

        if [ ! -f hpccoutf.txt ]; then
            echo "ERROR: hpccoutf.txt was not generated."
            echo
            echo "STDOUT tail:"
            tail -n 80 riscv64.stdout || true
            echo
            echo "STDERR tail:"
            tail -n 80 riscv64.stderr || true
            exit 1
        fi

        echo ">> hpccoutf.txt generated successfully."
        wc -l hpccoutf.txt
    '

log_info "Parsing HPCC riscv64 output..."

python3 "${APP_DIR}/scripts/parse_hpcc_output.py" \
    --input "${RUN_DIR}/hpccoutf.txt" \
    --output "${REPORT_JSON}" \
    --target "${ARCH}" \
    --execution "qemu-container"

echo
echo "RISC-V HPCC run completed."
echo "Raw output: ${RUN_DIR}/hpccoutf.txt"
echo "JSON report: ${REPORT_JSON}"