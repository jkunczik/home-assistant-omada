# Home Assistant Omada Add-On (Legacy v5)

This add-on brings the legacy **Omada Controller v5** directly into Home Assistant on 64-bit ARM (`aarch64`) and x86-64 (`amd64`) processors.

> **Status:** This legacy v5 add-on is **frozen at `5.15.24.19`** and no longer receives updates or rebuilds. The pre-built image remains available on Docker Hub for legacy hardware.

- **Recommended for:** Raspberry Pi 4 users and anyone on hardware that cannot run Omada v6 (MongoDB 7/8 requires ARMv8.2+ on ARM64 or AVX on standard x86-64).
- **Upgrading to v6:** If your hardware supports v6, install **Omada Stable v6** (or **Omada Stable v6 (HA OS)** on Raspberry Pi 5 + Home Assistant OS, or **Omada Stable v6 NO-AVX** on older x86-64 CPUs without AVX), back up your v5 configuration from the Omada web UI, and restore it into the new v6 add-on. See the [main README](https://github.com/jkunczik/home-assistant-omada#readme) for details.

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
