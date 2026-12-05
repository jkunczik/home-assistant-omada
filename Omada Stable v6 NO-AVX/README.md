# Home Assistant Omada Add-On v6 (No-AVX)

This add-on brings the Omada Controller v6 directly into Home Assistant.

**This is a special variant compiled with a MongoDB binary that does NOT require AVX instructions.**
This allows running Omada Controller v6 on older CPUs (like older Celerons, Pentiums, or some Xeons) that are otherwise incompatible with the standard MongoDB 5.0+ required by Omada v6.

## Compatibility

- **Supported:** x86-64 (`amd64`) CPUs without AVX support (e.g. older Celeron, Pentium, or Xeon processors), as well as standard x86-64 CPUs.
- **Not for ARM64 (`aarch64`):** AVX is an x86-64 instruction set and this image is built for `amd64` only.
  - **Raspberry Pi 5 (Home Assistant OS):** Use **Omada Stable v6 (HA OS)**.
  - **Raspberry Pi 5 (HA Supervised / non-HA OS):** Use **Omada Stable v6**.
  - **Raspberry Pi 4 / 3:** Use **Omada Stable** (v5), as these devices lack the ARMv8.2-A instructions required by MongoDB 5.0+.

## Configuration

Configuration options are identical to the standard Stable v6 variant. See the [main README](https://github.com/jkunczik/home-assistant-omada#readme) for details.

## Contribution

This add-on was originally inspired by Matt Bentley's
[docker-omada-controller](https://github.com/mbentley/docker-omada-controller)
and jkunczik's [home-assistant-omada](https://github.com/jkunczik/home-assistant-omada).
It incorporates a No-AVX MongoDB build originally inspired by [fenio/omada-controller-no-avx](https://github.com/fenio/omada-controller-no-avx).

Other than in the original docker omada controller,
this add-on stores all persistent data in the /data directory,
so that it is compatible with Home Assistant.
This Add-On would not be possible without the effort of other people.
Pull requests for version updates or new features are always more than welcome.
Special thanks goes to DraTrav for pushing this Add-On forward!
