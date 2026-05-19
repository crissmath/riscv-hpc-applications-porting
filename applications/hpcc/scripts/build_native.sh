#!/usr/bin/env bash

set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HPCC_DIR="${APP_DIR}/upstream/hpcc"
HPL_DIR="${HPCC_DIR}/hpl"

TEMPLATE="${APP_DIR}/configs/Make.Linux_x86_64.template"
MAKEFILE_DST="${HPL_DIR}/Make.Linux_x86_64"

BUILD_DIR="${APP_DIR}/build/native"
BIN_DST="${BUILD_DIR}/hpcc_x86_64"

if [ ! -d "${HPCC_DIR}" ]; then
    echo "HPCC source not found."
    echo "Run: bash applications/hpcc/scripts/fetch_hpcc.sh"
    exit 1
fi

if [ ! -f "${TEMPLATE}" ]; then
    echo "Missing template: ${TEMPLATE}"
    exit 1
fi

for cmd in make mpicc sed file; do
    if ! command -v "${cmd}" >/dev/null 2>&1; then
        echo "Missing required command: ${cmd}"
        exit 1
    fi
done

mkdir -p "${BUILD_DIR}"

echo "Generating HPCC/HPL Makefile for native x86_64..."
sed "s|@HPCC_HPL_DIR@|${HPL_DIR}|g" "${TEMPLATE}" > "${MAKEFILE_DST}"

echo "Cleaning previous native build..."
make -C "${HPCC_DIR}" arch=Linux_x86_64 clean || true

echo "Building HPCC native x86_64..."
make -C "${HPCC_DIR}" arch=Linux_x86_64

HPCC_BIN="$(find "${HPL_DIR}/bin/Linux_x86_64" -type f -name hpcc 2>/dev/null | head -n 1 || true)"

if [ -z "${HPCC_BIN}" ]; then
    HPCC_BIN="$(find "${HPCC_DIR}" -type f -name hpcc 2>/dev/null | head -n 1 || true)"
fi

if [ -z "${HPCC_BIN}" ]; then
    echo "HPCC binary not found after build."
    exit 1
fi

cp "${HPCC_BIN}" "${BIN_DST}"
chmod +x "${BIN_DST}"

echo
echo "Native HPCC binary:"
echo "${BIN_DST}"

echo
file "${BIN_DST}"