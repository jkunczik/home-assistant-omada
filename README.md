# Home Assistant Omada Add-On

![CI](https://github.com/jkunczik/home-assistant-omada/workflows/Build%20and%20Push%20Multi-Platform%20Docker%20Image/badge.svg)

This add-on integrates the Omada Controller directly into Home Assistant, supporting both 64-bit ARM (`aarch64`) and x86-64 (`amd64`) processors.

## Add-On Versions

- **Omada Stable v6**: The standard stable branch for Omada major version 6.
  - **Requires:** Modern x86_64 CPU (with AVX support) OR ARM64 CPU with ARMv8.2 support (e.g. Raspberry Pi 5).
  - **Incompatible with:** Raspberry Pi 4 (ARMv8.0) and older x86 CPUs without AVX.
  - **Not recommended for:** Raspberry Pi 5 running **Home Assistant OS** — use the HA OS variant below instead.
- **Omada Stable v6 (HA OS)**: A variant of the v6 add-on for Raspberry Pi 5 running Home Assistant OS.
  - **Designed for:** Raspberry Pi 5 + Home Assistant OS only.
  - **Uses MongoDB 7.0** (Ubuntu 22.04 base) to avoid a tcmalloc memory allocation crash that occurs when running MongoDB 8.0 inside HA OS containers on ARM64.
  - **Not for:** HA Supervised on Raspberry Pi OS, or any x86-64 setup — use the standard Stable v6 instead.
- **Omada Stable v6 NO-AVX**: A variant of the v6 add-on for older x86-64 hardware without AVX support.
  - **Designed for:** Older x86_64 CPUs (e.g., Celeron J1900, older Pentium/Xeon) that lack AVX instructions.
  - **Note:** This does **NOT** enable support for Raspberry Pi 4 (which fails due to missing ARMv8.2 instructions, unrelated to AVX).
- **Omada Stable**: The legacy stable branch for Omada v5.
  - **Recommended for:** Raspberry Pi 4 users and anyone who cannot upgrade to v6 due to hardware limitations.
- **Omada Beta**: Contains beta releases of the Omada Controller.

**NOTE (v5 → v6):** To upgrade from v5 to v6, you must install the appropriate `Omada Stable v6` add-on separately, manually back up your v5 configuration (via the Omada web interface), and restore it into the new v6 instance. Automatic migration is not supported.

**NOTE (v6.3 → v6.4):** Omada v6.4 introduces stricter upgrade requirements. Take a backup before upgrading:

- You **must upgrade from v6.3** — v6.2 and older cannot upgrade directly to v6.4.
- Update devices running firmware that v6.4 no longer supports **before upgrading**, using v6.3.
- The `Omada Stable v6` and `Omada Beta` add-ons check both requirements on the first start of v6.4, and refuse to start without changing your data if they are not met. Restore your backup to go back to v6.3. If `Omada Beta` already ran v6.4 and is stopped by this check, turn on `skip_upgrade_check`.
- The firmware upgrade port changed to **`8044/tcp`** (`upgrade_https_port` can no longer share management port `8043`). Existing users upgrading to v6.4 should update `upgrade_https_port` to `8044` in the add-on configuration and ensure `8044/tcp` is reachable from managed devices.

## Installation

To install this third-party add-on:

1. Open **Home Assistant** > **Settings** > **Add-ons** > **Add-on Store**.
2. Click the menu (three dots in the top-right corner) and select **Repositories**.
3. Paste the GitHub repository link into the field at the bottom:  
   `https://github.com/jkunczik/home-assistant-omada`.
4. Refresh the page if needed. The add-on will appear under **Home Assistant Omada**.

## Configuration Options

- **Enable Home Assistant SSL** (`enable_hass_ssl`): Use a custom SSL certificate configured in Home Assistant.
  - **Certificate file** (`certfile`): Full path to the certificate file (default `/ssl/fullchain.pem`, compatible with the Let's Encrypt add-on).
  - **Private key** (`keyfile`): Full path to the private key file (default `/ssl/privkey.pem`).
- **Management HTTP Port** (`manage_http_port`): HTTP port for the Omada web UI (default `8088`). To free port `8088` for another add-on, also change `portal_http_port`.
- **Management HTTPS Port** (`manage_https_port`): HTTPS port for the Omada web UI (default `8043`). Note that changing this port will not update Home Assistant's **Open Web UI** link.
- **Portal HTTP Port** (`portal_http_port`): HTTP port for the captive portal (default `8088`, shared with `manage_http_port` by default).
- **Portal HTTPS Port** (`portal_https_port`): HTTPS port for the captive portal (default `8843`).
- **Firmware Upgrade HTTPS Port** (`upgrade_https_port`): Port used for HTTPS firmware upgrades (`8043` on v6.3 and earlier; `8044` required on v6.4+).
- **Show Server Logs** (`show_server_logs`): Stream the Omada Controller `server.log` into the add-on log output (enabled by default).
- **Show MongoDB Logs** (`show_mongodb_logs`): Stream the internal `mongod.log` into the add-on log output for debugging database issues (disabled by default).
- **Java Maximum Heap** (`java_max_heap_mb`): Maximum Java heap for the Omada Controller in MB (default `1024`, minimum `256`). Setting this too low can make the controller slow or crash; `512` is a reasonable value for systems with little memory.
- **MongoDB Cache Size** (`mongodb_cache_gb`): Maximum MongoDB cache in GB (minimum `0.25`). Leave empty for the MongoDB default, 50% of (RAM - 1 GB). Lower values save memory but can cause more disk reads.
- **Skip Upgrade Check** (`skip_upgrade_check`): Upgrade to v6.4 even if the upgrade check fails. Take a backup first.

The memory options and the upgrade check option are empty by default. In Home Assistant, turn on **Show unused optional configuration options** to see them.

## Cloudflare Tunnel

If you are using a domain with Cloudflare for DNS,
you can expose your local Home Assistant instance through a Cloudflare Tunnel.
This eliminates the need to open a port on your local network or configure custom certificates.
Cloudflare handles TLS, making this a safer and more streamlined solution.

This [add-on](https://github.com/brenner-tobias/addon-cloudflared)
simplifies the integration of the tunnel into Home Assistant.
Additionally, Omada can be easily added as a secondary host alongside Home Assistant.

Follow the documentation to configure Omada under `Additional Hosts` as follows:

```yaml
- hostname: {MY_HOME_ASSISTANT_DOMAIN}
  service: https://{YOUR_LOCAL_HOME_ASSISTANT_IP}:8043
```

## Developing

For local development, use the `Omada Dev` directory.
A helper script `test_dev.sh` is provided in the root of the repository to simplify building and testing the add-on locally on your machine (macOS/Linux).

### Local Testing with test_dev.sh

The script automatically detects your architecture and creates a mock Home Assistant environment with a valid `options.json`.

```bash
# Run the test script (auto-detects architecture, uses the version from Omada Dev/config.yaml)
./test_dev.sh

# Run with specific Architecture
./test_dev.sh amd64

# Run with specific Architecture and Version
./test_dev.sh aarch64 6.3.0.112

# Run with specific Architecture, Version and Image Name
./test_dev.sh amd64 beta-6.4.0.55 my-custom-omada:test
```

The Web UI will be available at `https://localhost:8043`. You can inspect the logs directly in your terminal.

### Manual Build (Alternative)

If you prefer to build manually, ensure you provide the required build arguments:

```bash
# Build from the repository root
docker build \
  --build-arg BUILD_ARCH=amd64 \
  --build-arg INSTALL_VER=6.3.0.112 \
  -t omada-dev:local \
  "Omada Dev"
```

Refer to the
[Home Assistant Add-On Testing Documentation](https://developers.home-assistant.io/docs/add-ons/testing)
for more details on how to test within a full Home Assistant environment.

### Releasing a New Version

1. Update the version in `config.yaml` for the relevant variant(s).
   Ensure the version matches one listed in
   [this script](https://github.com/mbentley/docker-omada-controller-url/blob/master/omada_ver_to_url.sh).
   If it is needed to make a new add-on release for the same Omada version,
   a `-ha{d}` suffix can be added to the Omada version.
   - When releasing a new Omada v6 stable version, update `Omada Stable v6`, `Omada Stable v6 (HA OS)`, and `Omada Stable v6 NO-AVX` to keep all three variants in sync.
2. Thoroughly test the changes in a local environment.
   Once the tests pass and you're satisfied, create a pull request (PR) with the updates.
3. The pipeline will build docker images for every branch,
   but only push the images to the registry on `master`.

## Contribution

This add-on was originally inspired by Matt Bentley’s
[docker-omada-controller](https://github.com/mbentley/docker-omada-controller).
Special thanks to contributors for advancing this project.
This add-on was made possible thanks to their outstanding work.

Key differences from the original:

- Persistent data is stored in the `/data` directory, making it compatible with Home Assistant.
- Managed via S6-Overlay for Home Assistant compatibility.

Contributions are welcome! Feel free to submit pull requests for version updates, bug fixes, or new features.

<a href="https://github.com/jkunczik/home-assistant-omada/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=jkunczik/home-assistant-omada" />
</a>

Made with [contrib.rocks](https://contrib.rocks).
