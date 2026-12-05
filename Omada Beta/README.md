# Home Assistant Omada Add-On Beta

This add-on brings the Omada Controller Beta directly into Home Assistant on 64-bit ARM (`aarch64`) and x86-64 (`amd64`) processors.

Before upgrading from v5 to v6, or from v6.3 to v6.4, please read the upgrade notes in the [main README](https://github.com/jkunczik/home-assistant-omada#readme) and take a backup first.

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
