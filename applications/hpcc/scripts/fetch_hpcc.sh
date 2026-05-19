#!/usr/bin/env bash

set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM_DIR="${APP_DIR}/upstream"
HPCC_DIR="${UPSTREAM_DIR}/hpcc"

HPCC_REPO_URL="${HPCC_REPO_URL:-https://github.com/icl-utk-edu/hpcc.git}"
HPCC_REF="${HPCC_REF:-main}"

log() {
    printf '%s\n' "$1"
}

fail() {
    printf 'Error: %s\n' "$1" >&2
    exit 1
}

command -v git >/dev/null 2>&1 || fail "git is not installed or not available in PATH."

mkdir -p "${UPSTREAM_DIR}"

if [ ! -d "${HPCC_DIR}/.git" ]; then
    log "HPCC repository was not found."
    log "Cloning from: ${HPCC_REPO_URL}"
    git clone "${HPCC_REPO_URL}" "${HPCC_DIR}"
else
    log "HPCC repository already exists."
    log "Fetching the latest updates from origin..."
    git -C "${HPCC_DIR}" fetch origin --tags
fi

log "Preparing source at ref: ${HPCC_REF}"

if git -C "${HPCC_DIR}" show-ref --verify --quiet "refs/remotes/origin/${HPCC_REF}"; then
    log "Ref '${HPCC_REF}' is a remote branch. Updating local branch to match origin."
    git -C "${HPCC_DIR}" checkout -B "${HPCC_REF}" "origin/${HPCC_REF}"
else
    log "Ref '${HPCC_REF}' is treated as a tag, commit, or local ref."
    git -C "${HPCC_DIR}" checkout "${HPCC_REF}"
fi

CURRENT_COMMIT="$(git -C "${HPCC_DIR}" rev-parse --short HEAD)"

log ""
log "HPCC source is ready."
log "Location: ${HPCC_DIR}"
log "Current commit: ${CURRENT_COMMIT}"
