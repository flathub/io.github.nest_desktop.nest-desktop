# NEST Desktop Flatpak

NEST Desktop is build in Flatpak a utility in which users can run apps in isolation from the rest of the system.

## Flathub

Flathub is the central place for building and hosting Flatpak builds.

## Using the Flathub repository

To install applications that are hosted on Flathub, use the following:

```
flatpak remote-add flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install flathub <appId>
```

For more information and more applications see https://flathub.org

## Install NEST Desktop

To install NEST Desktop application from Flathub, use the following:

```
flatpak install --user flathub io.github.nest_desktop.nest-desktop
```

## Start NEST Desktop

Run it in the application desktop or start it in terminal:

```
flatpak run io.github.nest_desktop.nest-desktop
```

## Build from source

NEST Desktop is built with Electron from its source code. The npm dependencies are listed in
`modules/npm-sources.json`, so that the build needs no network access.

```
flatpak install --user flathub org.freedesktop.Sdk//26.08 org.freedesktop.Platform//26.08 \
  org.electronjs.Electron2.BaseApp//26.08 org.freedesktop.Sdk.Extension.node24//26.08
flatpak-builder --user --install --force-clean builddir io.github.nest_desktop.nest-desktop.yaml
```

## Update to a new NEST Desktop release

This regenerates `modules/npm-sources.json` from the `pnpm-lock.yaml` of the release and pins its commit in
`modules/electron-nest-desktop.yaml`, which both manifests use. Without a tag it uses the latest release. It requires
`git`, `curl` and [uv](https://docs.astral.sh/uv/).

```
scripts/update-npm-sources.sh v4.3.0
```

## Update NEST Server

This script generates `modules/python3-nest-server.yaml` from PyPI, with all its dependencies. It uses the latest
release unless a version is given, and requires `curl`, `flatpak` with the SDK, `python3` and
[uv](https://docs.astral.sh/uv/).

```
scripts/update-nest-server.sh 3.1.0
```

## Update NEST Simulator

Both manifests use the same modules, except for NEST Simulator itself: `io.github.nest_desktop.nest-desktop.yaml`
installs the package from PyPI and `io.github.nest_desktop.nest-desktop-cmake.yaml` builds its git repository with
CMake. Change its version by hand in both manifests: the version, URL and checksum of the PyPI package, and the tag
and commit of the repository.

The Python packages for NEST Simulator are listed in `modules/python3-requirements_nest-simulator.txt`. After changing
them, or to get their latest versions, regenerate their module:

```
scripts/update-nest-simulator-requirements.sh
```

## Update with GitHub Actions

The workflow `.github/workflows/update-modules.yml` runs these scripts and opens a pull request if anything changed.
Start it by hand in the Actions tab, optionally with specific versions. It does not build the Flatpak, so build and test
the update before merging it.
