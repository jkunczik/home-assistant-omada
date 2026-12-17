# Home Assistant Omada Add-On v6

This add-on brings the Omada Controller v6 directly into Home Assistant on 64-bit x86-64 (`amd64` with AVX) and 64-bit ARM (`aarch64` with ARMv8.2+) processors.

## Choosing the Right Variant

- **Raspberry Pi 5 running Home Assistant OS:** Use **Omada Stable v6 (HA OS)** instead (avoids a MongoDB 8.0 tcmalloc crash inside HA OS containers on ARM64).
- **Older x86-64 CPUs without AVX:** Use **Omada Stable v6 NO-AVX** instead.
- **Raspberry Pi 4 / older ARM64 (ARMv8.0):** Version 6 does not work on Raspberry Pi 4 due to MongoDB CPU requirements; use **Omada Stable** (v5) instead.

To upgrade from v5 to v6, back up your v5 configuration via the Omada web UI and restore it into this add-on. See the [main README](https://github.com/jkunczik/home-assistant-omada#readme) for full configuration and upgrade details.

**NOTE (v6.3 → v6.4):** Omada v6.4 introduces stricter upgrade requirements. Back up your v6.3 configuration via the Omada web UI and restore it into this add-on. See the [main README](https://github.com/jkunczik/home-assistant-omada#readme) for full configuration and upgrade details.

- You **must upgrade from v6.3** — v6.2 and older cannot upgrade directly to v6.4.
- Devices running firmware that v6.4 no longer supports block the upgrade (the controller refuses to start, without changing your data, until those devices are updated on v6.3).
- The firmware upgrade port changed to **`8044/tcp`** (`upgrade_https_port` can no longer share management port `8043`). Existing users upgrading to v6.4 should update `upgrade_https_port` to `8044` in the add-on configuration and ensure `8044/tcp` is reachable from managed devices.

## Contribution

This add-on was originally inspired by Matt Bentley's
[docker-omada-controller](https://github.com/mbentley/docker-omada-controller)
and jkunczik's [home-assistant-omada](https://github.com/jkunczik/home-assistant-omada),
and would not have been possible without their excellent work.
Other than in the original docker omada controller,
this add-on stores all persistent data in the /data directory,
so that it is compatible with Home Assistant.
This Add-On would not be possible without the effort of other people.
Pull requests for version updates or new features are always more than welcome.
Special thanks goes to DraTrav for pushing this Add-On forward!
