/*
    Zegar w obszarze powiadomień XP
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.workspace.calendar as PlasmaCalendar
import org.kde.kirigami as Kirigami

import "../code/strings.js" as Strings

PlasmoidItem {
    id: root

    readonly property real s: Math.max(1, height / 30)
    readonly property int k: Math.max(1, Math.round(s))
    property date now: new Date()
    // XP miał 11 px - powiększone na życzenie, żeby godzina była czytelna
    readonly property int fontPx: 15

    // kliknięcie zegara otwiera kalendarz (okienko apletu), jak zegar Plasmy
    preferredRepresentation: compactRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    TextMetrics {
        id: metrics
        font.family: "Tahoma"
        font.pixelSize: Math.round(root.fontPx * root.s)
        text: Qt.locale().toString(root.now, Qt.locale().timeFormat(Locale.ShortFormat))
    }

    toolTipMainText: Qt.locale().toString(now, "dddd, d MMMM yyyy")
    toolTipSubText: ""

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => disconnectSource(sourceName)
    }

    compactRepresentation: Item {
        Layout.minimumWidth: Math.ceil(metrics.advanceWidth) + Math.round(20 * root.s)
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        Layout.fillHeight: true

        // tło obszaru powiadomień: ta sama grafika XP co w org.plasmaxp.traystart (górny i dolny pas
        // oraz środek), lewa krawędź zostaje poza przyciętym obszarem
        Item {
            anchors.fill: parent
            clip: true
            BorderImage {
                id: xpTray
                x: -16 * root.k
                // przy wyższym panelu cała grafika jest powiększana k razy
                width: parent.width / root.k + 16
                height: parent.height / root.k
                scale: root.k
                transformOrigin: Item.TopLeft
                source: Qt.resolvedUrl("../images/xp/taskband_tray_horz.png")
                border { left: 16; top: 5; bottom: 3; right: 0 }
                horizontalTileMode: BorderImage.Stretch
                verticalTileMode: BorderImage.Stretch
                visible: status === BorderImage.Ready
            }
        }
        Rectangle {
            visible: !xpTray.visible
            anchors.fill: parent
            gradient: Gradient {
            GradientStop { position: 0.000; color: "#0c59b9" }
            GradientStop { position: 0.060; color: "#139ee9" }
            GradientStop { position: 0.100; color: "#18b5f2" }
            GradientStop { position: 0.140; color: "#139beb" }
            GradientStop { position: 0.190; color: "#1290e8" }
            GradientStop { position: 0.630; color: "#0d8dea" }
            GradientStop { position: 0.810; color: "#0d9ff1" }
            GradientStop { position: 0.880; color: "#0f9eed" }
            GradientStop { position: 0.910; color: "#119be9" }
            GradientStop { position: 0.940; color: "#1392e2" }
            GradientStop { position: 0.970; color: "#137ed7" }
            GradientStop { position: 1.000; color: "#095bc9" }
            }
        }
        Text {
            id: timeLabel
            anchors.centerIn: parent
            text: Qt.locale().toString(root.now, Qt.locale().timeFormat(Locale.ShortFormat))
            color: "#ffffff"
            font.family: "Tahoma"
            font.pixelSize: Math.round(root.fontPx * root.s)
            // ciemnoniebieski cień pod białymi cyframi - na jasnoniebieskim zasobniku sam biały
            // tekst był słabo czytelny
            style: Text.Raised
            styleColor: "#0a246a"
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onClicked: root.expanded = !root.expanded
        }
    }

    fullRepresentation: ColumnLayout {
        id: calendarColumn
        Layout.minimumWidth: Kirigami.Units.gridUnit * 18
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.minimumHeight: Kirigami.Units.gridUnit * 25
        Layout.preferredHeight: Kirigami.Units.gridUnit * 28
        spacing: Kirigami.Units.smallSpacing

        // pełna godzina z sekundami (format długi języka systemu, bez strefy czasowej)
        PlasmaComponents.Label {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.smallSpacing
            horizontalAlignment: Text.AlignHCenter
            text: Qt.locale().toString(root.now,
                      Qt.locale().timeFormat(Locale.LongFormat).replace(/\s*t+\s*/g, " ").trim())
            font.pixelSize: Kirigami.Theme.defaultFont.pixelSize * 2.4
            font.weight: Font.Light
        }
        PlasmaComponents.Label {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing
            Layout.bottomMargin: Kirigami.Units.smallSpacing
            horizontalAlignment: Text.AlignHCenter
            text: Qt.locale().toString(root.now, "dddd, d MMMM yyyy")
            font.pixelSize: Kirigami.Theme.defaultFont.pixelSize * 1.2
        }
        // --- kalendarz miesiąca: soboty, niedziele i święta wyróżnione ---
        // dane: PlasmaCalendar.Calendar (siatka dni) + wtyczka świąt Plasmy (KHolidays, region
        // według języka systemu). KHolidays nie odróżnia dni wolnych od okazji (Andrzejki,
        // Walentynki), dlatego dla Polski dni ustawowo wolne liczy isDayOffPl().
        PlasmaCalendar.EventPluginsManager {
            id: eventPlugins
            Component.onCompleted: enabledPlugins = ["holidaysevents"]
        }
        PlasmaCalendar.Calendar {
            id: cal
            days: 7
            weeks: 6
            firstDayOfWeek: Qt.locale().firstDayOfWeek
            today: root.now
            displayedDate: new Date()
            Component.onCompleted: daysModel.setPluginsManager(eventPlugins)
        }
        // zwiększane przy każdej zmianie danych świąt - odświeża wiązania z eventsForDate()
        property int eventsRevision: 0
        Connections {
            target: cal.daysModel
            function onDataChanged() { calendarColumn.eventsRevision++ }
            function onModelReset() { calendarColumn.eventsRevision++ }
        }
        readonly property color weekendColor: Kirigami.Theme.negativeTextColor
        readonly property color saturdayColor: Kirigami.ColorUtils.linearInterpolation(
            Kirigami.Theme.textColor, Kirigami.Theme.negativeTextColor, 0.6)
        readonly property color occasionColor: Kirigami.Theme.neutralTextColor

        function tint(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
        function sameDay(a, b) {
            return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth()
                && a.getDate() === b.getDate()
        }
        // dni wolne od pracy w Polsce (ustawa z 18.01.1951 r.; Wigilia od 2025 r.)
        function isDayOffPl(d) {
            const y = d.getFullYear(), m = d.getMonth() + 1, day = d.getDate()
            const fixed = ["1-1", "1-6", "5-1", "5-3", "8-15", "11-1", "11-11", "12-25", "12-26"]
            if (y >= 2025) fixed.push("12-24")
            if (fixed.indexOf(m + "-" + day) >= 0) return true
            // Wielkanoc (algorytm Meeusa/Jonesa/Butchera)
            const a = y % 19, b = Math.floor(y / 100), c = y % 100, dd = Math.floor(b / 4), e = b % 4
            const f = Math.floor((b + 8) / 25), g = Math.floor((b - f + 1) / 3)
            const h = (19 * a + b - dd - g + 15) % 30, i = Math.floor(c / 4), k = c % 4
            const l = (32 + 2 * e + 2 * i - h - k) % 7, mm = Math.floor((a + 11 * h + 22 * l) / 451)
            const em = Math.floor((h + l - 7 * mm + 114) / 31), ed = ((h + l - 7 * mm + 114) % 31) + 1
            // Niedziela i Poniedziałek Wielkanocny, Zielone Świątki (+49), Boże Ciało (+60)
            return [0, 1, 49, 60].some(off => sameDay(d, new Date(y, em - 1, ed + off)))
        }
        readonly property bool polish: Qt.locale().name.indexOf("pl") === 0
        function isDayOff(d) { return polish && isDayOffPl(d) }
        function eventTitles(d) {
            eventsRevision
            return cal.daysModel.eventsForDate(d).map(ev => ev.title).filter(t => !!t)
        }
        // święta i okazje widocznego miesiąca (lista pod kalendarzem)
        readonly property var monthHolidays: {
            eventsRevision
            const out = []
            for (let day = 1; day <= 31; day++) {
                const d = new Date(cal.year, cal.month - 1, day)
                if (d.getMonth() !== cal.month - 1) break
                let titles = eventTitles(d)
                const off = isDayOff(d)
                if (off && titles.length === 0) titles = [Strings.t("clockDayOff")]
                if (titles.length) out.push({ day: day, text: titles.join(", "), off: off })
            }
            return out
        }

        // nagłówek: < listopad 2026 >
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing
            PlasmaComponents.ToolButton {
                icon.name: "go-previous"
                onClicked: cal.previousMonth()
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().standaloneMonthName(cal.month - 1) + " " + cal.year
                font.bold: true
            }
            PlasmaComponents.ToolButton {
                icon.name: "go-jump-today"
                visible: cal.month !== root.now.getMonth() + 1 || cal.year !== root.now.getFullYear()
                onClicked: cal.resetToToday()
                PlasmaComponents.ToolTip.text: Strings.t("clockToday")
                PlasmaComponents.ToolTip.visible: hovered
            }
            PlasmaComponents.ToolButton {
                icon.name: "go-next"
                onClicked: cal.nextMonth()
            }
        }

        // nazwy dni tygodnia
        Row {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing
            Repeater {
                model: 7
                PlasmaComponents.Label {
                    readonly property int dow: (cal.firstDayOfWeek + index) % 7
                    width: daysGrid.width / 7
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.locale().dayName(dow, Locale.ShortFormat)
                    color: dow === 0 ? calendarColumn.weekendColor
                         : dow === 6 ? calendarColumn.saturdayColor : Kirigami.Theme.textColor
                    font.bold: dow === 0 || dow === 6
                    opacity: 0.8
                }
            }
        }

        Grid {
            id: daysGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            Layout.rightMargin: Kirigami.Units.smallSpacing
            columns: 7
            readonly property real cellW: width / 7
            readonly property real cellH: height / 6

            Repeater {
                model: cal.daysModel
                delegate: Item {
                    id: cell
                    required property int dayNumber
                    required property int monthNumber
                    required property int yearNumber
                    required property bool isCurrent
                    required property int eventCount
                    width: daysGrid.cellW
                    height: daysGrid.cellH

                    readonly property date date: new Date(yearNumber, monthNumber - 1, dayNumber)
                    readonly property int dow: date.getDay()
                    readonly property bool isToday: calendarColumn.sameDay(date, root.now)
                    readonly property bool dayOff: calendarColumn.isDayOff(date)
                    readonly property var titles: { eventCount; return calendarColumn.eventTitles(date) }

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: 3
                        color: cell.isToday ? Kirigami.Theme.highlightColor
                             : cell.dayOff ? calendarColumn.tint(calendarColumn.weekendColor, 0.28)
                             : (cell.dow === 0 || cell.dow === 6) ? calendarColumn.tint(calendarColumn.weekendColor, 0.10)
                             : hover.containsMouse ? calendarColumn.tint(Kirigami.Theme.highlightColor, 0.25)
                             : "transparent"
                        border.width: hover.containsMouse && !cell.isToday ? 1 : 0
                        border.color: Kirigami.Theme.highlightColor
                    }
                    PlasmaComponents.Label {
                        anchors.centerIn: parent
                        text: cell.dayNumber
                        font.pixelSize: Kirigami.Theme.defaultFont.pixelSize * 1.15
                        font.bold: cell.isToday || cell.dayOff || cell.dow === 0
                        color: cell.isToday ? Kirigami.Theme.highlightedTextColor
                             : (cell.dayOff || cell.dow === 0) ? calendarColumn.weekendColor
                             : cell.dow === 6 ? calendarColumn.saturdayColor
                             : Kirigami.Theme.textColor
                        opacity: cell.isCurrent ? 1 : 0.4
                    }
                    // kropka: okazja bez dnia wolnego (Andrzejki, Dzień Matki...)
                    Rectangle {
                        visible: cell.titles.length > 0 && !cell.dayOff
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: Math.max(3, parent.height * 0.12)
                        width: 5; height: 5; radius: 2.5
                        color: cell.isToday ? Kirigami.Theme.highlightedTextColor : calendarColumn.occasionColor
                        opacity: cell.isCurrent ? 1 : 0.4
                    }
                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        PlasmaComponents.ToolTip.text: cell.titles.length ? cell.titles.join("\n")
                                                       : cell.dayOff ? Strings.t("clockDayOff") : ""
                        PlasmaComponents.ToolTip.visible: containsMouse && PlasmaComponents.ToolTip.text !== ""
                        PlasmaComponents.ToolTip.delay: Kirigami.Units.toolTipDelay
                    }
                }
            }
            WheelHandler {
                onWheel: event => event.angleDelta.y > 0 ? cal.previousMonth() : cal.nextMonth()
            }
        }

        // lista świąt miesiąca
        ColumnLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.largeSpacing
            Layout.rightMargin: Kirigami.Units.largeSpacing
            spacing: 0
            visible: calendarColumn.monthHolidays.length > 0
            Repeater {
                model: calendarColumn.monthHolidays
                RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    PlasmaComponents.Label {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 1.5
                        horizontalAlignment: Text.AlignRight
                        text: modelData.day + "."
                        font.bold: modelData.off
                        color: modelData.off ? calendarColumn.weekendColor : Kirigami.Theme.textColor
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        text: modelData.text
                        elide: Text.ElideRight
                        font.bold: modelData.off
                        color: modelData.off ? calendarColumn.weekendColor : Kirigami.Theme.textColor
                        opacity: modelData.off ? 1 : 0.8
                    }
                }
            }
        }
        PlasmaComponents.ToolButton {
            Layout.alignment: Qt.AlignHCenter
            icon.name: "preferences-system-time"
            text: Strings.t("clockSettings")
            onClicked: {
                root.expanded = false
                executable.connectSource("systemsettings kcm_clock")
            }
        }
        // po każdym otwarciu kalendarz wraca do bieżącego miesiąca
        Connections {
            target: root
            function onExpandedChanged() { if (root.expanded) cal.resetToToday() }
        }
    }
}
