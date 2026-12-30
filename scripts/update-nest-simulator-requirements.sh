#!/bin/bash
# Generate modules/python3-requirements_nest-simulator.yaml for the cmake manifest.
# The packages are listed in requirements/requirements_nest-simulator.txt.
# Usage: scripts/update-nest-simulator-requirements.sh
# Requires: flatpak with org.freedesktop.Sdk, uv
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
source scripts/lib/pypi-module.sh

[[ $# -eq 0 ]] || die "Usage: $0"
name="requirements_nest-simulator"
branch="$(sdk_branch io.github.nest_desktop.nest-desktop-cmake.yaml)"
write_module "modules/python3-${name}.yaml" "python3-${name}" "${branch}" \
  "scripts/update-nest-simulator-requirements.sh" \
  --prefer-wheels "${WHEELS}" --requirements-file "requirements/${name}.txt"
