#!/usr/bin/env bash

set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

BIN="${APP_DIR}/build/native/hpcc_x86_64"
INPUT_SRC="${APP_DIR}/configs/hpccinf.small.txt"

RUN_DIR="${APP_DIR}/build/native/run"
REPORT_DIR="${APP_DIR}/reports"
REPORT_JSON="${REPORT_DIR}/hpcc_native_x86_64_report.json"

NP="${NP:-1}"

if [ ! -x "${BIN}" ]; then
    echo "Native HPCC binary not found."
    echo "Run: bash applications/hpcc/scripts/build_native.sh"
    exit 1
fi

if [ ! -f "${INPUT_SRC}" ]; then
    echo "Input file not found: ${INPUT_SRC}"
    exit 1
fi

if ! command -v mpirun >/dev/null 2>&1; then
    echo "Missing required command: mpirun"
    exit 1
fi

mkdir -p "${RUN_DIR}"
mkdir -p "${REPORT_DIR}"

cp "${INPUT_SRC}" "${RUN_DIR}/hpccinf.txt"

rm -f "${RUN_DIR}/hpccoutf.txt"
rm -f "${RUN_DIR}/native.stdout"
rm -f "${RUN_DIR}/native.stderr"

MPI_ARGS=()

if [ "$(id -u)" -eq 0 ]; then
    MPI_ARGS+=(--allow-run-as-root)
fi

echo "Running HPCC native x86_64"
echo "NP=${NP}"
echo "RUN_DIR=${RUN_DIR}"

(
    cd "${RUN_DIR}"
    mpirun "${MPI_ARGS[@]}" -np "${NP}" "${BIN}" \
        > native.stdout \
        2> native.stderr
)

if [ ! -f "${RUN_DIR}/hpccoutf.txt" ]; then
    echo "hpccoutf.txt was not generated."
    echo
    echo "STDOUT:"
    cat "${RUN_DIR}/native.stdout" || true
    echo
    echo "STDERR:"
    cat "${RUN_DIR}/native.stderr" || true
    exit 1
fi

python3 "${APP_DIR}/scripts/parse_hpcc_output.py" \
    --input "${RUN_DIR}/hpccoutf.txt" \
    --output "${REPORT_JSON}" \
    --target "x86_64" \
    --execution "native"

echo
echo "Native HPCC run completed."
echo "Raw output: ${RUN_DIR}/hpccoutf.txt"
echo "JSON report: ${REPORT_JSON}"