#!/usr/bin/env bash

set -euo pipefail

# Shared configuration for HPCC riscv64 inspection scripts.
# This file is sourced by the other scripts.

ARCH="${ARCH:-riscv64}"
MAKE_ARCH="Linux_${ARCH}"
IMAGE_NAME="${IMAGE_NAME:-hpcc-${ARCH}-builder}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "${SCRIPT_DIR}/../.." && pwd)"
REPO_ROOT="$(cd "${APP_DIR}/../.." && pwd)"

BIN_REL="applications/hpcc/build/${ARCH}/hpcc_${ARCH}"
BIN_ABS="${REPO_ROOT}/${BIN_REL}"

INSPECTION_REL="applications/hpcc/build/${ARCH}/inspection"
INSPECTION_DIR="${REPO_ROOT}/${INSPECTION_REL}"

DISASM_REL="${INSPECTION_REL}/hpcc_${ARCH}.disasm"
DISASM_ABS="${REPO_ROOT}/${DISASM_REL}"

MAKEFILE_REL="applications/hpcc/upstream/hpcc/hpl/Make.${MAKE_ARCH}"
MAKEFILE_ABS="${REPO_ROOT}/${MAKEFILE_REL}"

log_info() {
    echo
    echo "[INFO] $1"
}

log_error() {
    echo
    echo "[ERROR] $1" >&2
    exit 1
}

prepare_output_dir() {
    mkdir -p "${INSPECTION_DIR}"
}

require_docker() {
    if ! command -v docker >/dev/null 2>&1; then
        log_error "Docker is required."
    fi
}

require_image() {
    if ! docker image inspect "${IMAGE_NAME}" >/dev/null 2>&1; then
        log_error "Docker image not found: ${IMAGE_NAME}. Run build_riscv64_container.sh first."
    fi
}

require_binary() {
    if [ ! -x "${BIN_ABS}" ]; then
        log_error "RISC-V binary not found: ${BIN_ABS}. Run build_riscv64_container.sh first."
    fi
}

require_file() {
    local file_path="$1"
    local message="$2"

    if [ ! -f "${file_path}" ]; then
        log_error "${message}: ${file_path}"
    fi
}

run_in_riscv64_container() {
    local command="$1"

    docker run --rm \
        --platform "linux/${ARCH}" \
        -v "${REPO_ROOT}:/work/repo" \
        -w /work/repo \
        "${IMAGE_NAME}" \
        bash -lc "${command}"
}