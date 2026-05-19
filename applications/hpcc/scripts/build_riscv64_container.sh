#!/usr/bin/env bash

# Exit on error, undefined variables, and pipe failures
set -euo pipefail

# ==============================================================================
# 1. Configuration & Paths (Host)
# ==============================================================================
ARCH="riscv64"
MAKE_ARCH="Linux_${ARCH}"
IMAGE_NAME="hpcc-${ARCH}-builder"

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd "${APP_DIR}/../.." && pwd)"

DOCKERFILE="${APP_DIR}/docker/Dockerfile.${ARCH}"
HPCC_DIR="${APP_DIR}/upstream/hpcc"
TEMPLATE="${APP_DIR}/configs/Make.${MAKE_ARCH}.template"

BUILD_DIR="${APP_DIR}/build/${ARCH}"
BIN_DST="${BUILD_DIR}/hpcc_${ARCH}"

# ==============================================================================
# 2. Logging & Pre-flight Checks
# ==============================================================================
log_info() { echo -e "\n[\e[34mINFO\e[0m] $1"; }
log_err()  { echo -e "\n[\e[31mERROR\e[0m] $1" >&2; exit 1; }

if [ ! -d "${HPCC_DIR}" ]; then
    log_err "HPCC source not found. Run: bash applications/hpcc/scripts/fetch_hpcc.sh"
fi

if [ ! -f "${TEMPLATE}" ]; then
    log_err "Missing template: ${TEMPLATE}"
fi

if ! command -v docker >/dev/null 2>&1; then
    log_err "Docker is required for this step."
fi

mkdir -p "${BUILD_DIR}"

# ==============================================================================
# 3. Build Docker Image
# ==============================================================================
log_info "Building ${ARCH} Docker image..."
docker build \
    --platform "linux/${ARCH}" \
    -t "${IMAGE_NAME}" \
    -f "${DOCKERFILE}" \
    "${REPO_ROOT}"

# ==============================================================================
# 4. Cross-Compile HPCC via Docker
# ==============================================================================
log_info "Building HPCC inside ${ARCH} container..."

# We use a Heredoc (<< 'EOF') to pass the script to the container cleanly.
# The single quotes around 'EOF' prevent the host from expanding variables,
# allowing the container to handle them. We pass parameters using `-e`.
docker run --rm -i \
    --platform "linux/${ARCH}" \
    -v "${REPO_ROOT}:/work/repo" \
    -w /work/repo \
    -e ARCH="${ARCH}" \
    -e MAKE_ARCH="${MAKE_ARCH}" \
    -e APP_DIR_REL="applications/hpcc" \
    "${IMAGE_NAME}" bash -s << 'EOF'

# --- START OF CONTAINER SCRIPT ---
set -euo pipefail

# use absolute dir 
REPO_ROOT="/work/repo"
APP_DIR="${REPO_ROOT}/${APP_DIR_REL}"

HPCC_DIR="${APP_DIR}/upstream/hpcc"
HPL_DIR="${HPCC_DIR}/hpl"
TEMPLATE="${APP_DIR}/configs/Make.${MAKE_ARCH}.template"
MAKEFILE_DST="${HPL_DIR}/Make.${MAKE_ARCH}"
BUILD_OUT_DIR="${APP_DIR_REL}/build/${ARCH}"
BIN_OUT="${BUILD_OUT_DIR}/hpcc_${ARCH}"

echo ">> Container Architecture:"
uname -m

echo ">> MPI Compiler:"
mpicc --version | head -n 1

echo ">> HPCC_DIR=${HPCC_DIR}"
echo ">> HPL_DIR=${HPL_DIR}"

# checking hpl.h
echo ">> Checking hpl.h:"
test -f "${HPL_DIR}/include/hpl.h"
ls -l "${HPL_DIR}/include/hpl.h"

echo ">> Generating HPCC/HPL Makefile..."
sed "s|@HPCC_HPL_DIR@|${HPL_DIR}|g" "${TEMPLATE}" > "${MAKEFILE_DST}"

echo ">> Cleaning previous builds..."
make -C "${HPCC_DIR}" arch="${MAKE_ARCH}" clean || true

echo ">> Compiling HPCC..."
make -C "${HPCC_DIR}" arch="${MAKE_ARCH}"

echo ">> Locating generated binary..."
HPCC_BIN="$(find "${HPL_DIR}/bin/${MAKE_ARCH}" -type f -name hpcc 2>/dev/null | head -n 1 || true)"

if [ -z "${HPCC_BIN}" ]; then
    HPCC_BIN="$(find "${HPCC_DIR}" -type f -name hpcc 2>/dev/null | head -n 1 || true)"
fi

if [ -z "${HPCC_BIN}" ]; then
    echo "ERROR: HPCC binary not found after build."
    exit 1
fi

echo ">> Exporting binary to build directory..."
mkdir -p "${BUILD_OUT_DIR}"
cp "${HPCC_BIN}" "${BIN_OUT}"
chmod +x "${BIN_OUT}"
# --- END OF CONTAINER SCRIPT ---

EOF

# ==============================================================================
# 5. Verification
# ==============================================================================
log_info "RISC-V HPCC binary generated successfully:"
echo "${BIN_DST}"

echo
file "${BIN_DST}"