# Salaat Times

A Serpantinum bar plugin that displays prayer times from the Al-Adhan API.
The bar button shows the next upcoming prayer and its time; open it to see the full daily schedule.

---

## Install

```sh
serpantinum plugin install muojoba/prayer-times
serpantinum plugin install muojoba/prayer-times@v1.0.2
```

## Configure

Open **Settings → Plugins**, select Salaat Times, and your prayer times are determined by your location.

## Data and privacy

The plugin requests daily timings from `api.aladhan.com`. Your configured coordinates, calculation method, and Asr school are sent to AlAdhan to calculate the times. The request uses the shell's `network` permission and requires no API key.

The last successful response is saved locally in the plugin's settings for the matching date and configuration, so it remains available during a temporary network failure. The plugin does not send analytics or unrelated data.

## Develop

```sh
git clone https://github.com/muojoba/salaat-plugin.git && cd salaat-plugin
serpantinum plugin link .
serpantinum plugin validate .
```

The plugin refreshes at startup, when settings change, and hourly.
