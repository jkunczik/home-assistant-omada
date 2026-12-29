# AGENTS.md

Guidance for AI coding agents working in this repository.

## Project Overview

This is a **Home Assistant Add-on Repository** packaging the TP-Link Omada Software Controller for `amd64` and `aarch64` (`arm64`) architectures.

Key design characteristics:

- Built on Home Assistant Ubuntu base images (`ghcr.io/home-assistant/*-base-ubuntu`) with **S6-Overlay v3** supervising both `mongod` and the Omada Controller Java process.
- Persistent controller data and logs are stored in `/data` (symlinked from `/opt/tplink/EAPController/{data,logs}`) for Home Assistant compatibility.
- Uses `bashio` for reading Home Assistant add-on options (`/data/options.json`) and logging.

## Repository Structure

All container build artifacts live in a **single build context (`Omada Dev/`)**. The other top-level directories contain only Home Assistant add-on metadata (`config.yaml`, `CHANGELOG.md`, `README.md`, `translations/`, `icon.png`, `logo.png`) pointing to pre-built Docker Hub images.

| Directory | Docker Hub Image / Target | Dockerfile | Platforms | Purpose |
| --- | --- | --- | --- | --- |
| `Omada Dev/` | *(local build only)* | `Omada Dev/Dockerfile` | `amd64`, `arm64` | Single build context for all variants; local dev & testing |
| `Omada Beta/` | `jeruntu/home-assistant-omada-beta` | `Omada Dev/Dockerfile` | `amd64`, `arm64` | Beta Omada Controller releases |
| `Omada Stable v6/` | `jeruntu/home-assistant-omada-stable-v6` | `Omada Dev/Dockerfile` | `amd64`, `arm64` | Standard v6 stable (x86_64 w/ AVX, ARM64 v8.2+ e.g. RPi 5 non-HAOS) |
| `Omada Stable v6 (HA OS)/` | `jeruntu/home-assistant-omada-stable-v6-haos` | `Omada Dev/haos.dockerfile` | `arm64` | RPi 5 on Home Assistant OS (Ubuntu 22.04 + MongoDB 7.0) |
| `Omada Stable v6 NO-AVX/` | `jeruntu/home-assistant-omada-stable-no-avx` | `Omada Dev/noavx.dockerfile` | `amd64` | Older x86_64 CPUs lacking AVX (replaces `mongod` with `jeruntu/mongodb-no-avx:7.0`) |
| `Omada Stable/` | `jeruntu/home-assistant-omada-stable` | *(frozen / not built)* | `amd64`, `arm64` | Frozen legacy v5 (`5.15.24.19`) for RPi 4 / hardware incompatible with v6; excluded from CI |

Other key files:

- `repository.json`: Home Assistant add-on repository manifest.
- `test_dev.sh`: Local Docker build-and-run helper script.
- `.github/actions/version-checks/action.yml`: Composite action validating Omada version URLs.
- `.github/workflows/`: CI/CD workflows (`check-omada-versions.yaml`, `docker-build.yaml`, `docker-publish.yaml`).

> **Note:** Directory names contain spaces (e.g. `"Omada Dev"`, `"Omada Stable v6 (HA OS)"`). Always quote paths in shell commands and scripts. Do not rename variant directories without updating all GitHub Actions workflows.

## Build & Runtime Architecture

### Dockerfiles (`Omada Dev/`)

- `Dockerfile`: Ubuntu 24.04 (`noble`), multi-arch (`amd64`, `arm64`). Supports both `TARGETARCH` (Buildx: `arm64`) and `BUILD_ARCH` (HA Supervisor: `aarch64`), and both `INSTALL_VER` and `BUILD_VERSION`.
- `haos.dockerfile`: Ubuntu 22.04 (`jammy`), `arm64`-only. Hardcodes `ARCH=arm64` so `install.sh` selects MongoDB 7.0, avoiding a MongoDB 8.0 tcmalloc 1GB-aligned `mmap` crash inside HA OS containers on ARM64.
- `noavx.dockerfile`: Ubuntu 24.04, `amd64`-only. Hardcodes `ARCH=amd64` and copies `/usr/local/bin/mongod` from `jeruntu/mongodb-no-avx:7.0` over `/usr/bin/mongod`.

### Installation (`Omada Dev/install.sh`)

- Resolves `INSTALL_VER` via `https://omada-controller-url.mbentley.net/hooks/omada_ver_to_url?omada-ver=${INSTALL_VER}`.
- **MongoDB selection**:
  - Omada v6 on `arm64` + Ubuntu `jammy` (`haos.dockerfile`) → MongoDB `7.0`
  - All other Omada v6 builds → MongoDB `8.0`
  - Omada v5 is **not supported** by `Omada Dev/install.sh` (exits with an error; `Omada Stable` is frozen at `5.15.24.19`)
- **Java selection**:
  - Omada `6.4+` → `openjdk-21-jre-headless`
  - Omada `6.0–6.3` → `openjdk-17-jre-headless`
- Handles beta archive quirks (`.zip`, `.tar.gz.gz`, `.gz`) when `INSTALL_VER` matches `^beta.*`.

### S6 Services & Entrypoint (`Omada Dev/rootfs/` & `Omada Dev/entrypoint.sh`)

- `rootfs/etc/cont-init.d/01-omada-init`: Runs synchronously before S6 services start; creates the `omada` user/group (`508:508`), creates `/data/{data/db,data/keystore,logs}`, symlinks `/opt/tplink/EAPController/{data,logs}` to `/data/{data,logs}`, and fixes directory ownership only when needed.
- `rootfs/etc/s6-overlay/s6-rc.d/mongodb/run`: Runs internal `mongod` as UID/GID `508:508` (`omada`) on `127.0.0.1:27217` with `--dbpath /opt/tplink/EAPController/data/db`. Sets `--wiredTigerCacheSizeGB` when `mongodb_cache_gb` is configured.
- `rootfs/etc/s6-overlay/s6-rc.d/omada-controller/run`: Launches `/entrypoint.sh /usr/bin/java ... com.tplink.smb.omada.starter.OmadaLinuxMain`, with the maximum heap from `java_max_heap_mb` (default 1024).
- `rootfs/etc/s6-overlay/s6-rc.d/omada-controller/dependencies.d/mongodb`: Makes s6 stop the controller before MongoDB. `timeout-kill` (30000 ms) force-kills a controller that hangs on stop (known in Omada 6.3), so MongoDB still has time to shut down cleanly within `stop_timeout: 60`.
- `rootfs/etc/s6-overlay/s6-rc.d/log-server/run` & `rootfs/etc/s6-overlay/s6-rc.d/log-mongodb/run`: Dedicated S6 services that tail `server.log` / `mongod.log` as `omada` when `show_server_logs` / `show_mongodb_logs` is enabled (and idle via `sleep infinity` when disabled, since s6 would restart a service that exits). The controller and MongoDB depend on their log service, so the logs also cover startup and shutdown.
- `entrypoint.sh`:
  - Reads add-on options via `bashio` (`enable_hass_ssl`, `certfile`, `keyfile`, `manage_http_port`, `manage_https_port`, `portal_http_port`, `portal_https_port`, `upgrade_https_port`).
  - Restores missing property files from `properties.defaults/`.
  - Imports HA SSL cert/key into PKCS12 keystore (`data/keystore/eap.keystore`) when `enable_hass_ssl` is true.
  - Writes port overrides and `mongo.external=true` / `eap.mongod.uri=mongodb://127.0.0.1:27217/omada` into `omada.properties` (telling Omada not to spawn its own MongoDB).
  - Injects `cloudsdk-*.jar` into the Java classpath if present.
  - Waits for internal MongoDB (`127.0.0.1:27217`) to accept connections, then `exec gosu omada "${@}"`.
- Shutdown must fit within `stop_timeout: 60` (in `config.yaml`): up to 30 seconds for the controller (`timeout-kill`), the rest for MongoDB.
- New services belong in `rootfs/etc/s6-overlay/s6-rc.d/` with an empty file in `rootfs/etc/s6-overlay/user-bundles.d/user/contents.d/`. Do not use the legacy `services.d`.
- `healthcheck.sh`: Checks `https://127.0.0.1:<port>/api/info`, with the port from `manage.https.port` in `omada.properties` (falls back to `MANAGE_HTTPS_PORT`, then `8043`).

## Common Workflows & Conventions

### Updating Omada Controller Versions

1. **Verify the version resolves** before making edits:

   ```bash
   curl -sf "https://omada-controller-url.mbentley.net/hooks/omada_ver_to_url?omada-ver=<VERSION>"
   ```

2. **Keep v6 Stable variants in sync**: When updating Stable v6, update `version` in `config.yaml` and add a changelog entry to `CHANGELOG.md` in **all three** directories:
   - `Omada Stable v6/`
   - `Omada Stable v6 (HA OS)/`
   - `Omada Stable v6 NO-AVX/`
   - **TODO before the next Stable v6 release:** the memory options are currently exposed in Beta/Dev only. Add these lines to `schema` in all three `config.yaml` files, mention them in each `CHANGELOG.md`, remove "currently Beta only" from `README.md`, then remove this note:

     ```yaml
     java_max_heap_mb: int(256,)?
     mongodb_cache_gb: float(0.25,)?
     ```

3. **Beta updates**: Update `Omada Beta/config.yaml`, `Omada Beta/CHANGELOG.md`, and typically `Omada Dev/config.yaml` to match.
4. **Add-on-only releases (`-ha<N>` suffix)**: Whenever releasing a Dockerfile, script, or runtime fix without changing the upstream Omada version, append `-ha1` (or increment `-ha2`, etc.) to `version` in `config.yaml` **and** prepend a corresponding entry to `CHANGELOG.md` for every affected active variant (`Omada Beta`, `Omada Stable v6`, `Omada Stable v6 (HA OS)`, `Omada Stable v6 NO-AVX`, plus `Omada Dev/config.yaml`). **Never bump `Omada Stable` (v5)** — it is frozen at `5.15.24.19`. Both CI and `Omada Dev/install.sh` strip `-ha[0-9]+$` to obtain `VERSION_OMADA` for download, while CI tags the published Docker image with the full `VERSION_HA`.
   - **Important:** `docker-publish.yaml` skips building/pushing if `<image>:<VERSION_HA>` already exists on Docker Hub. Any runtime/Dockerfile change that needs to be published for an existing Omada version **must** bump `version` in `config.yaml` and update `CHANGELOG.md`.
   - **TODO before the next Stable v6 release:** the shutdown fix is not released to Stable v6 yet. Add these lines to all three `CHANGELOG.md` files, then remove this note:

     ```markdown
     - Fix MongoDB sometimes being force-killed on stop instead of shutting down cleanly
     - Stop the Omada Controller before MongoDB, and force-kill the controller if it has not stopped after 30 seconds (it can hang on stop in Omada 6.3)
     ```

5. **Changelog format**: Prepend entries at the top of `CHANGELOG.md` following the existing style:

   ```markdown
   ## Version release <version> YYYY-MM-DD

   - Updated to Omada version <version>
   ```

6. **Check Java/MongoDB requirements**: When bumping to a new minor/major Omada version (e.g., 6.4+), verify `Omada Dev/install.sh` selects the required OpenJDK and MongoDB versions.
7. **Config & translations**: If adding or changing `options`/`schema` in `config.yaml`, update `Omada Dev/translations/en.yaml` (all active v6/Beta variant `translations/` directories are symlinks to `../Omada Dev/translations`).
   - Note that `Omada Stable` (v5) is frozen and decoupled (its `translations/`, `icon.png`, and `logo.png` are static copies; it uses `ports:` mapping instead of `host_network: true` and keeps `enable_workaround_509`).
   - Note `upgrade_https_port` defaults to `8044` in 6.4+ (`Omada Beta`/`Omada Dev`) and `8043` in 6.3.x (`Omada Stable v6*`).

### Local Testing

Use `test_dev.sh` from the repository root to build `Omada Dev` and run it with a mock `/data/options.json` (Web UI at `https://localhost:8043`):

```bash
./test_dev.sh                              # Auto-detects host arch, version from Omada Dev/config.yaml
./test_dev.sh amd64 6.3.0.112              # Specific arch and version
./test_dev.sh aarch64 beta-6.4.0.55 my-omada:test
```

To test alternative Dockerfiles locally:

```bash
# HA OS (ARM64, MongoDB 7.0)
docker buildx build --platform linux/arm64 -f "Omada Dev/haos.dockerfile" \
  --build-arg INSTALL_VER=6.3.0.112 -t omada-haos:test "Omada Dev"

# NO-AVX (AMD64)
docker buildx build --platform linux/amd64 -f "Omada Dev/noavx.dockerfile" \
  --build-arg INSTALL_VER=6.3.0.112 -t omada-noavx:test "Omada Dev"
```

## CI/CD Pipelines

- **`check-omada-versions.yaml`** (PRs to `master`): Extracts `version` from `config.yaml` (stripping `-ha[0-9]+$`) for `Beta`, `Dev`, `Stable v6`, `Stable v6 (HA OS)`, and `Stable v6 NO-AVX` and verifies availability via `.github/actions/version-checks`.
- **`docker-build.yaml`** (pushes to non-`master` branches and PRs to `master`): Validates versions and builds (without pushing, using GitHub Actions cache) `dev`, `beta`, `stable-v6` (`linux/amd64,linux/arm64`), `no-avx` (`linux/amd64`), and `haos` (`linux/arm64`).
- **`docker-publish.yaml`** (pushes to `master`): Builds and pushes multi-platform images for `beta`, `stable-v6`, `stable-no-avx`, and `stable-v6-haos` (`fail-fast: false`) to Docker Hub (`jeruntu/home-assistant-omada-<target>:<VERSION_HA>`) when that tag does not already exist. `Omada Stable` (v5) is frozen and excluded from CI.

## Guardrails

- **Shared build context**: Changes in `Omada Dev/` (`Dockerfile`, `install.sh`, `entrypoint.sh`, `healthcheck.sh`, `rootfs/`) affect **all** active v6/Beta add-on variants on their next build. Verify compatibility with `Stable v6`, `Beta`, `haos.dockerfile` (Ubuntu 22.04 / MongoDB 7.0), and `noavx.dockerfile`. Do **not** bump or modify frozen `Omada Stable` (v5).
- **Version bumps & changelogs**: Always bump `version` (with `-ha<N>` for add-on-only fixes) in `config.yaml` and update `CHANGELOG.md` for all affected active published variants (`Omada Beta`, `Omada Stable v6`, `Omada Stable v6 (HA OS)`, `Omada Stable v6 NO-AVX`, plus `Omada Dev/config.yaml`) when shipping changes to `Omada Dev/` — otherwise CI skips publishing the updated images and Home Assistant users will not receive the update or see release notes.
- **Script permissions**: Preserve executable permissions (`chmod +x`) on `install.sh`, `entrypoint.sh`, `healthcheck.sh`, `rootfs/etc/cont-init.d/*`, `rootfs/etc/s6-overlay/s6-rc.d/*/run`, and `test_dev.sh`.
- **Shell scripts**: `install.sh` runs under `bash` (`#!/usr/bin/env bash`), `entrypoint.sh` and S6 `run` scripts use `bashio`, and `healthcheck.sh` uses POSIX `#!/bin/sh`. Keep scripts compatible with their respective shells and safe with `set -e`.
