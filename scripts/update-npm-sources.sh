#!/bin/bash
# Generate modules/npm-sources.json for a NEST Desktop release and pin its commit in the manifests.
# Usage: scripts/update-npm-sources.sh [tag]    (e.g. v4.3.0, default: latest release)
# Requires: git, curl, uv
set -euo pipefail

REPO="nest-desktop/nest-desktop"
GENERATOR_COMMIT="9d86d336a39b9af38b86f114b6ce5820fe260f91"
GENERATOR="git+https://github.com/flatpak/flatpak-builder-tools@${GENERATOR_COMMIT}#subdirectory=node"

# Latest stable tag, such as v4.3.0. Short tags (v4.3) and pre-releases are left out.
latest_tag() {
  git ls-remote --tags --refs "https://github.com/${REPO}" | sed -n 's|.*refs/tags/\(v[0-9]*\.[0-9]*\.[0-9]*\)$|\1|p' |
    sort -V | tail -n 1
}

tag="${1:-}"
[[ $# -gt 0 ]] || tag="$(latest_tag)"
if [[ $# -gt 1 || ! "${tag}" =~ ^v[0-9]+(\.[0-9]+){1,2}([.-]?[0-9A-Za-z]+)*$ ]]; then
  echo "Usage: $0 [tag]    (e.g. v4.3.0)" >&2
  exit 2
fi

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# The peeled entry (^{}) of an annotated tag comes last and names the commit.
commit="$(git ls-remote "https://github.com/${REPO}" "refs/tags/${tag}" "refs/tags/${tag}^{}" | tail -n 1 | cut -f 1)"
if [[ ! "${commit}" =~ ^[0-9a-f]{40}$ ]]; then
  echo "Tag ${tag} not found in ${REPO}" >&2
  exit 1
fi

workdir="$(mktemp -d)"
trap 'rm -rf "${workdir}"' EXIT

for file in package.json pnpm-lock.yaml pnpm-workspace.yaml; do
  curl -fsSL -o "${workdir}/${file}" "https://raw.githubusercontent.com/${REPO}/${commit}/${file}"
done

uvx --from "${GENERATOR}" flatpak-node-generator --pnpm-store-version v11 --no-playwright-browsers \
  -o "${workdir}/npm-sources.json" pnpm "${workdir}/pnpm-lock.yaml"
mv "${workdir}/npm-sources.json" modules/npm-sources.json

# Replace the commit on the line after the nest-desktop git URL.
for manifest in io.github.nest_desktop.nest-desktop*.yaml; do
  sed -i "\|url: https://github.com/${REPO}\$|{n;s|commit: .*|commit: ${commit}|}" "${manifest}"
  grep -q "commit: ${commit}" "${manifest}" || { echo "Could not update ${manifest}" >&2; exit 1; }
done

echo "Pinned NEST Desktop ${tag} (${commit})"
