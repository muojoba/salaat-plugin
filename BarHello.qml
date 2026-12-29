import QtQuick
import QtQuick.Controls
import qs.sdk

BarFace {

    Rectangle {
        color: plugin.theme.surface0
        radius: plugin.theme.borderRadius
}

    id: root
    width:400

    property real latitude: Number(plugin.setting("latitude", 9.0765))
    property real longitude: Number(plugin.setting("longitude", 7.3986))
    property int method: Number(plugin.setting("calculation_method", 3))
    property int school: Number(plugin.setting("school", 0))
    property var timings: ({})
    property string hijriDateText: ""
    property string statusText: plugin.t("loading", "Loading prayer times…")
    property string nextPrayerText: ""
    property string lastRequestKey: ""
    property int requestId: 0
    property bool initialized: false

    function validLocation() {
        return isFinite(latitude) && isFinite(longitude)
                && latitude >= -90 && latitude <= 90
                && longitude >= -180 && longitude <= 180
    }

    function dateStamp() {
        const now = new Date()
        const day = String(now.getDate()).padStart(2, "0")
        const month = String(now.getMonth() + 1).padStart(2, "0")
        return `${day}-${month}-${now.getFullYear()}`
    }

    function formatHijriDate(hijriDate) {
        if (!hijriDate || !hijriDate.day || !hijriDate.month
                || !hijriDate.month.en || !hijriDate.year)
            return ""

        return plugin.t("hijri_date_format", "{day} {month} {year} AH")
                .replace("{day}", hijriDate.day)
                .replace("{month}", hijriDate.month.en)
                .replace("{year}", hijriDate.year)
    }

    function updateNextPrayer() {
        const prayers = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]
        const now = new Date()
        const currentMinutes = now.getHours() * 60 + now.getMinutes()
        let nextPrayer = ""
        let nextTime = ""

        for (let i = 0; i < prayers.length; i++) {
            const name = prayers[i]
            const match = String(timings[name] || "").match(/^(\d{1,2}):(\d{2})/)
            if (!match)
                continue

            const prayerMinutes = Number(match[1]) * 60 + Number(match[2])
            if (prayerMinutes >= currentMinutes) {
                nextPrayer = name
                nextTime = match[0]
                break
            }
        }

        if (!nextPrayer) {
            const fajrMatch = String(timings.Fajr || "").match(/^(\d{1,2}):(\d{2})/)
            if (fajrMatch) {
                nextPrayer = "Fajr"
                nextTime = fajrMatch[0]
            }
        }

        if (!nextPrayer) {
            nextPrayerText = statusText
            return
        }

        nextPrayerText = plugin.t("next_prayer_format", "Next: {prayer} {time}")
                .replace("{prayer}", plugin.t(nextPrayer.toLowerCase(), nextPrayer))
                .replace("{time}", nextTime)
    }

    function refresh(force) {
        const currentRequestId = ++requestId
        hijriDateText = ""
        if (!validLocation()) {
            timings = ({})
            statusText = plugin.t("invalid_location", "Enter valid coordinates in plugin settings.")
            return
        }

        const day = dateStamp()
        const key = `${day}|${latitude.toFixed(5)}|${longitude.toFixed(5)}|${method}|${school}`
        if (!force && key === lastRequestKey)
            return
        lastRequestKey = key

        const cachedText = plugin.setting("prayer_cache", "")
        let hasCache = false
        if (cachedText) {
            try {
                const cached = JSON.parse(cachedText)
                if (cached.key === key && cached.timings) {
                    timings = cached.timings
                    hijriDateText = String(cached.hijriDate || "")
                    updateNextPrayer()
                    statusText = plugin.t("updating_saved", "Updating saved prayer times…")
                    hasCache = true
                }
            } catch (error) {
                plugin.log.warn("Could not read saved prayer times: " + error)
            }
        }

        if (!plugin.permissions.has("network")) {
            statusText = hasCache
                    ? plugin.t("offline_saved", "Network permission is off; showing saved times.")
                    : plugin.t("network_disabled", "Enable network permission to load prayer times.")
            if (!hasCache)
                timings = ({})
            return
        }

        if (!hasCache)
            timings = ({})
        statusText = hasCache
                ? plugin.t("updating_saved", "Updating saved prayer times…")
                : plugin.t("loading", "Loading prayer times…")
        const url = "https://api.aladhan.com/v1/timings/" + day
                + "?latitude=" + encodeURIComponent(latitude)
                + "&longitude=" + encodeURIComponent(longitude)
                + "&method=" + encodeURIComponent(method)
                + "&school=" + encodeURIComponent(school)

        plugin.fetch(url, { timeout: 15000 }, (status, text, json) => {
            if (currentRequestId !== requestId)
                return

            if (status < 200 || status >= 300 || !json
                    || Number(json.code) !== 200 || !json.data || !json.data.timings) {
                plugin.log.warn("AlAdhan request failed with HTTP status " + status)
                lastRequestKey = ""
                statusText = hasCache
                        ? plugin.t("saved_request_failed", "Refresh failed; showing saved times.")
                        : plugin.t("request_failed", "Could not load prayer times. Check your connection.")
                return
            }

            const responseTimings = json.data.timings
            const result = {
                Fajr: String(responseTimings.Fajr || ""),
                Dhuhr: String(responseTimings.Dhuhr || ""),
                Asr: String(responseTimings.Asr || ""),
                Maghrib: String(responseTimings.Maghrib || ""),
                Isha: String(responseTimings.Isha || "")
            }
            if (!result.Fajr || !result.Dhuhr || !result.Asr
                    || !result.Maghrib || !result.Isha) {
                plugin.log.warn("AlAdhan response did not contain all five prayer times")
                lastRequestKey = ""
                statusText = hasCache
                        ? plugin.t("saved_request_failed", "Refresh failed; showing saved times.")
                        : plugin.t("invalid_response", "The service returned incomplete prayer times.")
                return
            }

            timings = result
            hijriDateText = formatHijriDate(json.data.date && json.data.date.hijri)
            statusText = json.data.date ? json.data.date.readable : ""
            updateNextPrayer()
            plugin.setSetting("prayer_cache", JSON.stringify({
                key: key,
                timings: result,
                hijriDate: hijriDateText
            }))
        })
    }

    onLatitudeChanged: if (initialized) refresh(true)
    onLongitudeChanged: if (initialized) refresh(true)
    onMethodChanged: if (initialized) refresh(true)
    onSchoolChanged: if (initialized) refresh(true)

    Component.onCompleted: {
        initialized = true
        refresh(true)
    }

    Timer {
        interval: 60 * 60 * 1000
        repeat: true
        running: true
        onTriggered: root.refresh(true)
    }

    Timer {
        interval: 60 * 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.updateNextPrayer()
    }

    PluginButton {
        text: hoverHandler.hovered
                ? "🌙 " + (root.hijriDateText
                        || plugin.t("hijri_date_unavailable", "Hijri date unavailable"))
                : "🌙 " + (root.nextPrayerText || root.statusText)

        HoverHandler {
            id: hoverHandler
        }

        Menu {
            id: prayerMenu

            MenuItem {
                text: root.statusText
                enabled: false
            }

            // Repeater {
            //     model: ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]

            //     MenuItem {
            //         required property string modelData
            //         text: plugin.t(modelData.toLowerCase(), modelData)
            //                 + "  " + (root.timings[modelData] || "--:--")
            //         enabled: false
            //     }
            // }
        }
    }
}
