#!/bin/bash
# Generate modules/python3-nest-server.yaml from PyPI.
# Usage: scripts/update-nest-server.sh [version]    (default: latest release)
# Requires: curl, flatpak with org.freedesktop.Sdk, python3, uv
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
source scripts/lib/pypi-module.sh

[[ $# -le 1 ]] || die "Usage: $0 [version]"
version="$(resolve_version nest-server "${1:-}")"
generate_module nest-server "${version}"
