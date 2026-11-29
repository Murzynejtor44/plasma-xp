/*
    XP Pasek zadań - przyciski okien w stylu Windows XP
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager
import org.kde.plasma.plasma5support as P5Support

import "../code/strings.js" as Str

PlasmoidItem {
    id: root

    readonly property real s: Math.max(1, height / 30)
    readonly property int buttonSpacing: Math.round(3 * s)
    readonly property int maxButtonWidth: Math.round(Plasmoid.configuration.maxButtonWidth * s)
    readonly property int minButtonWidth: Math.round(36 * s)

    // Gdy przyciski nie mieszczą się nawet w najmniejszej szerokości, XP pokazuje z prawej
    // strony strzałki ▲▼ i przewija przyciski "rzędami" - tutaj stronami.
    readonly property int arrowWidth: Math.round(17 * s)
    readonly property int fitAll: Math.max(1, Math.floor((width + buttonSpacing) / (minButtonWidth + buttonSpacing)))
    readonly property bool overflow: tasksModel.count > fitAll
    readonly property real buttonsArea: overflow ? width - arrowWidth - buttonSpacing : width
    readonly property int perPage: overflow
        ? Math.max(1, Math.floor((buttonsArea + buttonSpacing) / (minButtonWidth + buttonSpacing)))
        : Math.max(1, tasksModel.count)
    readonly property int pageCount: Math.max(1, Math.ceil(tasksModel.count / perPage))
    property int page: 0
    onPageCountChanged: page = Math.min(page, pageCount - 1)
    onOverflowChanged: if (!overflow) page = 0

    readonly property int buttonWidth: tasksModel.count === 0 ? maxButtonWidth
        : overflow ? Math.floor((buttonsArea - buttonSpacing * (perPage - 1)) / perPage)
        : Math.max(minButtonWidth, Math.min(maxButtonWidth,
            Math.floor((width - buttonSpacing * (tasksModel.count - 1)) / tasksModel.count)))

    // przewija do strony z przyciskiem (np. aktywnego okna), jak XP
    function showIndex(i) {
        if (overflow && i >= 0) {
            page = Math.min(pageCount - 1, Math.floor(i / perPage));
        }
    }

    // Kaskadowo / Sąsiadująco (xp-arrange, skrypt KWin); ids = okna grupy, bez ids = cały pulpit
    function arrange(mode, ids) {
        const list = (ids || []).map(id => "'" + String(id).replace(/[^A-Za-z0-9{}-]/g, "") + "'").join(" ");
        executable.connectSource('"$HOME/.local/bin/xp-arrange" ' + mode + " " + list);
    }

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.minimumWidth: minButtonWidth

    // przypięcie programu z okna do paska zadań (obszar Szybkie uruchamianie, xp-pin)
    function pinLauncher(url) {
        const quoted = "'" + String(url).replace(/'/g, "'\\''") + "'";
        executable.connectSource('"$HOME/.local/bin/xp-pin" taskbar-add ' + quoted);
    }

    // prawy przycisk na pustym miejscu paska - jak w XP
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: Str.t("cascade")
            icon.name: "window-duplicate"
            onTriggered: root.arrange("cascade")
        },
        PlasmaCore.Action {
            text: Str.t("tileH")
            icon.name: "view-split-top-bottom"
            onTriggered: root.arrange("tileh")
        },
        PlasmaCore.Action {
            text: Str.t("tileV")
            icon.name: "view-split-left-right"
            onTriggered: root.arrange("tilev")
        },
        PlasmaCore.Action {
            text: Str.t("showDesktop")
            icon.name: "user-desktop"
            onTriggered: executable.connectSource('qdbus6 org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "Show Desktop"')
        },
        PlasmaCore.Action {
            isSeparator: true
        },
        PlasmaCore.Action {
            text: Str.t("taskManager")
            icon.name: "utilities-system-monitor"
            onTriggered: executable.connectSource('"$HOME/.local/bin/xp-run" taskmgr')
        }
    ]

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => disconnectSource(sourceName)
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    TaskManager.TasksModel {
        id: tasksModel

        sortMode: TaskManager.TasksModel.SortManual
        groupMode: Plasmoid.configuration.groupSimilar ? TaskManager.TasksModel.GroupApplications : TaskManager.TasksModel.GroupDisabled
        groupInline: false
        // XP grupuje okna dopiero, gdy pasek się zapełni, i tylko tyle programów, ile trzeba
        // (zaczynając od tego z największą liczbą okien) - pozostałe są na liście wyjątków
        groupingWindowTasksThreshold: root.groupThreshold
        groupingAppIdBlacklist: root.noGroupApps
        separateLaunchers: false
        hideActivatedLaunchers: true
        launchInPlace: true
        taskReorderingEnabled: true

        // jak w standardowym Menedżerze zadań Plasmy. Bez filterHidden: na Waylandzie "ukryte"
        // znaczy "zminimalizowane" (libtaskmanager), a XP pokazuje zminimalizowane okna na pasku.
        filterByCurrentVirtualDesktop: true
        filterByScreen: Plasmoid.configuration.onlyCurrentScreen
        filterByActivity: true

        screenGeometry: Plasmoid.containment.screenGeometry
        activity: activityInfo.currentActivity
    }

    // te same okna bez grupowania - do policzenia, ile okien ma każdy program
    TaskManager.TasksModel {
        id: flatTasks
        sortMode: TaskManager.TasksModel.SortDisabled
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByCurrentVirtualDesktop: true
        filterByScreen: Plasmoid.configuration.onlyCurrentScreen
        filterByActivity: true
        screenGeometry: Plasmoid.containment.screenGeometry
        activity: activityInfo.currentActivity
    }

    // tyle przycisków mieści się na pasku bez grupowania
    readonly property int groupThreshold: Math.max(1, Math.floor(width / Math.round(110 * s)))
    property var noGroupApps: []

    function updateGrouping() {
        const counts = {};
        let windows = 0;
        for (let i = 0; i < flatTasks.count; ++i) {
            const idx = flatTasks.makeModelIndex(i);
            if (flatTasks.data(idx, TaskManager.AbstractTasksModel.IsWindow) !== true) {
                continue;
            }
            const app = String(flatTasks.data(idx, TaskManager.AbstractTasksModel.AppId) || "");
            counts[app] = (counts[app] || 0) + 1;
            windows++;
        }
        const apps = Object.keys(counts).filter(a => a !== "");
        const candidates = apps.filter(a => counts[a] >= 2).sort((a, b) => counts[b] - counts[a]);
        const grouped = {};
        let buttons = windows;
        for (const app of candidates) {
            if (buttons <= groupThreshold) {
                break;
            }
            grouped[app] = true;
            buttons -= counts[app] - 1;
        }
        const list = apps.filter(a => !grouped[a]).sort();
        if (JSON.stringify(list) !== JSON.stringify(noGroupApps)) {
            noGroupApps = list;
        }
    }
    Connections {
        target: flatTasks
        function onCountChanged() { Qt.callLater(root.updateGrouping) }
        function onDataChanged() { Qt.callLater(root.updateGrouping) }
    }
    onGroupThresholdChanged: Qt.callLater(updateGrouping)
    Component.onCompleted: updateGrouping()

    fullRepresentation: Item {
        id: taskArea
        anchors.fill: parent

        Item {
            id: viewport
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: Math.round(3 * root.s)
            anchors.bottomMargin: Math.round(2 * root.s)
            width: root.buttonsArea
            clip: root.overflow

            ListView {
                id: taskList
                x: -root.page * root.perPage * (root.buttonWidth + root.buttonSpacing)
                y: 0
                height: parent.height
                width: Math.max(parent.width, tasksModel.count * (root.buttonWidth + root.buttonSpacing))
                orientation: ListView.Horizontal
                interactive: false
                spacing: root.buttonSpacing
                model: tasksModel
                boundsBehavior: Flickable.StopAtBounds

                delegate: TaskButton {
                    width: root.buttonWidth
                    height: taskList.height
                    uiScale: root.s
                    tasks: tasksModel
                    listView: taskList
                }

                moveDisplaced: Transition {
                    NumberAnimation { properties: "x"; duration: 100 }
                }
            }
        }

        // strzałki przewijania (oryginalne przyciski przewijania Luna)
        Column {
            visible: root.overflow
            anchors.right: parent.right
            anchors.verticalCenter: viewport.verticalCenter
            ScrollArrow {
                width: root.arrowWidth
                height: Math.floor(viewport.height / 2)
                up: true
                enabled: root.page > 0
                onClicked: root.page--
            }
            ScrollArrow {
                width: root.arrowWidth
                height: Math.floor(viewport.height / 2)
                up: false
                enabled: root.page < root.pageCount - 1
                onClicked: root.page++
            }
        }

        WheelHandler {
            enabled: root.overflow
            onWheel: event => {
                if (event.angleDelta.y > 0) {
                    root.page = Math.max(0, root.page - 1);
                } else if (event.angleDelta.y < 0) {
                    root.page = Math.min(root.pageCount - 1, root.page + 1);
                }
            }
        }
    }
}
