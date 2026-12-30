#!/bin/bash
# Generate modules/python3-nest-simulator.yaml from PyPI.
# Usage: scripts/update-nest-simulator.sh [version]    (default: latest release)
# Requires: curl, flatpak with org.freedesktop.Sdk, python3, uv
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
source scripts/lib/pypi-module.sh

# Compiled dependencies that are taken as wheels, because their sdists need further build tools.
WHEELS="contourpy,fonttools,kiwisolver,matplotlib,numpy,pillow"

[[ $# -le 1 ]] || die "Usage: $0 [version]"
version="$(resolve_version nest-simulator "${1:-}")"
# packaging: the SDK has it but the runtime does not, and matplotlib imports it.
# scikit-build-core: builds NEST Simulator from its sdist.
generate_module nest-simulator "${version}" \
  --prefer-wheels "${WHEELS}" --ignore-installed packaging packaging scikit-build-core
