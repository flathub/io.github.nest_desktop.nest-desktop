#!/bin/bash
# Generate modules/python3-requirements_nest-simulator.yaml for both manifests.
# The packages are listed in modules/python3-requirements_nest-simulator.txt.
# Usage: scripts/update-nest-simulator-requirements.sh
# Requires: flatpak with org.freedesktop.Sdk, uv
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
source scripts/lib/pypi-module.sh

# Compiled packages that are taken as wheels, because their sdists need further build tools.
WHEELS="contourpy,fonttools,kiwisolver,matplotlib,numpy,pillow"

[[ $# -eq 0 ]] || die "Usage: $0"
name="python3-requirements_nest-simulator"
branch="$(sdk_branch "${MANIFEST}")"
# packaging is in the SDK but not in the runtime, so pip has to install it anyway.
write_module "modules/${name}.yaml" "${name}" "${branch}" \
  "scripts/update-nest-simulator-requirements.sh" \
  --prefer-wheels "${WHEELS}" --ignore-installed packaging --requirements-file "modules/${name}.txt"
