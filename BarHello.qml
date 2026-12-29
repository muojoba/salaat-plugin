import QtQuick
import qs.sdk

BarFace {
    id: root

    readonly property var prayerData: plugin.main

    Grid {
        columns: root.isVertical ? 1 : 2
        spacing: root.s(6)
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter

        PluginIcon {
            text: ""
            font.pixelSize: root.s(14)
        }

        PluginText {
            text: hoverHandler.hovered
                    ? (root.prayerData && root.prayerData.hijriDateText
                            ? root.prayerData.hijriDateText
                            : plugin.t("hijri_date_unavailable", "Hijri date unavailable"))
                    : (root.prayerData
                            ? root.prayerData.nextPrayerText || root.prayerData.statusText
                            : plugin.t("loading", "Loading prayer times…"))
            font.pixelSize: root.s(13)
        }
    }

    Item {
        parent: root
        anchors.fill: parent

        HoverHandler {
            id: hoverHandler
            enabled: !root.isPreview
        }
    }

    Component.onCompleted: {
        if (!isPreview && plugin.main)
            plugin.main.refresh(false)
    }
}
