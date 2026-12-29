# Salaat Times

A Serpantinum bar plugin that displays Fajr, Dhuhr, Asr, Maghrib, and Isha prayer times from the AlAdhan API.
The bar button shows the next upcoming prayer and its time; open it to see the full daily schedule.

## Configure

Open **Settings → Plugins**, select Salaat Times, and set your latitude and longitude in decimal degrees. The defaults point to Abuja, Nigeria. Choose the calculation method and Asr juristic school used in your area.

## Data and privacy

The plugin requests daily timings from `api.aladhan.com`. Your configured coordinates, calculation method, and Asr school are sent to AlAdhan to calculate the times. The request uses the shell's `network` permission and requires no API key.

The last successful response is saved locally in the plugin's settings for the matching date and configuration, so it remains available during a temporary network failure. The plugin does not send analytics or unrelated data.

## Develop

```sh
serpantinum plugin link .
serpantinum plugin validate .
```

The plugin refreshes at startup, when settings change, and hourly.
