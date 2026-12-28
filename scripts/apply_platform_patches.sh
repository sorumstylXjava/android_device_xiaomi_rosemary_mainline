#!/usr/bin/env bash
# Apply required platform patches before building the ROM.
set -euo pipefail
DEVICE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TOP="$(cd "$DEVICE_DIR/../../.." && pwd)"
CONNECTIVITY_DIR="$TOP/packages/modules/Connectivity"
PATCH_FILE="$DEVICE_DIR/patches/0001-connectivity-jniClatCoordinator-BPF-selinux-mismatch.patch"

if [ ! -d "$CONNECTIVITY_DIR" ]; then
    echo "error: $CONNECTIVITY_DIR not found (sync the Shinkai tree first)" >&2
    exit 1
fi

if git -C "$CONNECTIVITY_DIR" rev-parse --git-dir >/dev/null 2>&1; then
    if git -C "$CONNECTIVITY_DIR" apply --reverse --check "$PATCH_FILE" >/dev/null 2>&1; then
        echo "Connectivity patch already applied"
    else
        git -C "$CONNECTIVITY_DIR" am --3way "$PATCH_FILE"
        echo "Applied Connectivity patch"
    fi
else
    echo "error: $CONNECTIVITY_DIR is not a git checkout" >&2
    exit 1
fi
