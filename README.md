# Prayer times

A Serpantinum bar plugin that displays prayer times from the Al-Adhan API.
The bar shows the next upcoming prayer and its time. Hover over it to see the Hijri date for the configured location.

---

## Install

```sh
serpantinum plugin install muojoba/salaat-plugin
serpantinum plugin install muojoba/salaat-plugin@v1.0.3
```

## Configure

Open **Settings → Plugins**, select Prayer times, and set your latitude, longitude, calculation method, and Asr school. The default coordinates are for Abuja, Nigeria.

## Data and privacy

The plugin requests daily timings from `api.aladhan.com`. Your configured coordinates, calculation method, and Asr school are sent to AlAdhan to calculate the times. The request uses the shell's `network` permission and requires no API key.

The last successful response is saved locally in the plugin's settings for the matching date and configuration, so it remains available during a temporary network failure. The plugin does not send analytics or unrelated data.

## Develop

```sh
git clone https://github.com/muojoba/salaat-plugin.git && cd salaat-plugin
serpantinum plugin link .
serpantinum plugin validate .
```

The plugin refreshes when a non-preview bar module first loads, when settings change, and hourly. The shared `PluginMain` performs requests once for all bar instances.
