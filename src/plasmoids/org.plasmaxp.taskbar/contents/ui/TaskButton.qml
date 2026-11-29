/*
    Przycisk okna na pasku zadań XP
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras

import "../code/strings.js" as Str

Item {
    id: button

    required property var model
    required property int index
    property var tasks
    property ListView listView
    property real uiScale: 1

    readonly property var modelIndex: tasks.makeModelIndex(index)
    readonly property bool isGroup: model.IsGroupParent === true
    readonly property bool active: model.IsActive === true
    readonly property bool attention: model.IsDemandingAttention === true && !active
    readonly property bool hot: mouseArea.containsMouse
    readonly property bool down: mouseArea.pressed || active || groupMenu.status === PlasmaExtras.Menu.Open

    property bool flashOn: false
    property int flashCount: 0

    Timer {
        // XP miga pomarańczowo przycisk okna, które wymaga uwagi
        interval: 550
        repeat: true
        running: button.attention && button.flashCount < 14
        onTriggered: {
            button.flashOn = !button.flashOn;
            button.flashCount++;
        }
    }
    onAttentionChanged: {
        flashCount = 0;
        flashOn = attention;
    }
    // gdy okno staje się aktywne, pasek przewija się do jego przycisku (przy strzałkach ▲▼)
    onActiveChanged: if (active) root.showIndex(index)

    // oryginalne przyciski paska zadań Luna (instaluje xp-assets)
    readonly property string xpState: down ? (hot ? "press_hover_" : "press_") : (hot ? "hover_" : "")
    Image {
        id: xpBody
        anchors.fill: parent
        anchors.margins: 2
        source: Qt.resolvedUrl("../images/xp/taskband_button_" + button.xpState + "body.png")
        fillMode: Image.Stretch
        visible: status === Image.Ready
    }
    BorderImage {
        anchors.fill: parent
        source: Qt.resolvedUrl("../images/xp/taskband_button_" + button.xpState + "border.png")
        border { left: 2; top: 2; right: 2; bottom: 2 }
        visible: xpBody.visible
    }

    Rectangle {
        id: face
        anchors.fill: parent
        // bez oryginałów - rysowany zapas; z oryginałami tylko pomarańczowe mruganie
        visible: !xpBody.visible || (button.attention && button.flashOn)
        radius: 3 * button.uiScale
        antialiasing: true
        gradient: (button.attention && button.flashOn) ? attentionGradient
            : button.down ? (button.hot ? activeHotGradient : activeGradient)
            : (button.hot ? hotGradient : normalGradient)

        Gradient {
            id: normalGradient
            GradientStop { position: 0.0; color: "#4f95f7" }
            GradientStop { position: 0.5; color: "#3d84f4" }
            GradientStop { position: 1.0; color: "#3577ec" }
        }
        Gradient {
            id: hotGradient
            GradientStop { position: 0.0; color: "#73b6ff" }
            GradientStop { position: 1.0; color: "#4c9bfc" }
        }
        Gradient {
            id: activeGradient
            GradientStop { position: 0.0; color: "#17459f" }
            GradientStop { position: 0.2; color: "#1e52b7" }
            GradientStop { position: 1.0; color: "#215bc6" }
        }
        Gradient {
            id: activeHotGradient
            GradientStop { position: 0.0; color: "#2453b0" }
            GradientStop { position: 0.2; color: "#2a61c8" }
            GradientStop { position: 1.0; color: "#2e69d2" }
        }
        Gradient {
            id: attentionGradient
            GradientStop { position: 0.0; color: "#ffc27a" }
            GradientStop { position: 1.0; color: "#f29a2e" }
        }

        // wypukłość: jasna góra/lewa, ciemna prawa/dół (odwrotnie gdy wciśnięty)
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: 1
            color: button.down ? "#000000" : "#ffffff"
            opacity: button.down ? 0.35 : 0.30
        }
        Rectangle {
            x: 1; y: 1; width: 1; height: parent.height - 2
            color: button.down ? "#000000" : "#ffffff"
            opacity: button.down ? 0.45 : 0.20
        }
        Rectangle {
            x: parent.width - 1; y: 2; width: 1; height: parent.height - 4
            color: "#000000"
            opacity: button.down ? 0.10 : 0.30
        }
    }

    Kirigami.Icon {
        id: icon
        x: Math.round(7 * button.uiScale) + (button.down ? 1 : 0)
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: button.down ? 1 : 0
        width: Math.round(16 * button.uiScale)
        height: width
        source: button.model.decoration
        animated: false
        active: button.hot
    }

    Text {
        id: label
        anchors.left: icon.right
        anchors.leftMargin: Math.round(5 * button.uiScale)
        anchors.right: groupArrow.visible ? groupArrow.left : parent.right
        anchors.rightMargin: Math.round(5 * button.uiScale)
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: button.down ? 1 : 0
        visible: button.width > Math.round(44 * button.uiScale)
        text: button.isGroup ? (button.model.ChildCount + " " + (button.model.AppName || button.model.display))
                             : (button.model.display || "")
        elide: Text.ElideRight
        color: "#ffffff"
        font.family: "Tahoma"
        font.pixelSize: Math.round(11 * button.uiScale)
        textFormat: Text.PlainText
    }

    // strzałka grupy (▼)
    Canvas {
        id: groupArrow
        visible: button.isGroup && button.width > Math.round(60 * button.uiScale)
        anchors.right: parent.right
        anchors.rightMargin: Math.round(7 * button.uiScale)
        anchors.verticalCenter: parent.verticalCenter
        width: Math.round(7 * button.uiScale)
        height: Math.round(4 * button.uiScale)
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.fillStyle = "#ffffff";
            ctx.beginPath();
            ctx.moveTo(0, 0);
            ctx.lineTo(width, 0);
            ctx.lineTo(width / 2, height);
            ctx.closePath();
            ctx.fill();
        }
    }

    PlasmaCore.ToolTipArea {
        anchors.fill: parent
        active: label.truncated || !label.visible
        mainText: button.model.display || ""
        location: PlasmaCore.Types.BottomEdge
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

        property point pressPos
        property bool dragging: false

        onPressed: mouse => {
            pressPos = Qt.point(mouse.x, mouse.y);
            dragging = false;
        }
        onPositionChanged: mouse => {
            if (!pressed || mouse.buttons !== Qt.LeftButton) {
                return;
            }
            if (!dragging && Math.abs(mouse.x - pressPos.x) > 8) {
                dragging = true;
            }
            if (dragging) {
                // przeciąganie przycisków zmienia kolejność
                const p = mapToItem(button.listView.contentItem, mouse.x, mouse.y);
                const target = button.listView.indexAt(p.x, button.height / 2);
                if (target >= 0 && target !== button.index) {
                    button.tasks.move(button.index, target);
                }
            }
        }
        onReleased: dragging = false
        onClicked: mouse => {
            if (dragging) {
                return;
            }
            if (mouse.button === Qt.RightButton) {
                button.openContextMenu();
            } else if (mouse.button === Qt.MiddleButton) {
                button.tasks.requestNewInstance(button.modelIndex);
            } else if (button.isGroup) {
                button.openGroupMenu();
            } else if (button.model.IsActive && !button.model.IsMinimized) {
                button.tasks.requestToggleMinimized(button.modelIndex);
            } else {
                button.tasks.requestActivate(button.modelIndex);
            }
        }
    }

    // przeciągnięcie pliku nad przycisk aktywuje okno (jak w XP)
    DropArea {
        anchors.fill: parent
        onEntered: dropTimer.restart()
        onExited: dropTimer.stop()
        Timer {
            id: dropTimer
            interval: 700
            onTriggered: {
                if (!button.isGroup) {
                    button.tasks.requestActivate(button.modelIndex);
                }
            }
        }
    }

    function publishGeometry() {
        const p = button.mapToGlobal(0, 0);
        tasks.requestPublishDelegateGeometry(modelIndex, Qt.rect(p.x, p.y, width, height), button);
    }
    onXChanged: Qt.callLater(publishGeometry)
    onWidthChanged: Qt.callLater(publishGeometry)
    Component.onCompleted: Qt.callLater(publishGeometry)

    // ---------------------------------------------------- menu grupy okien
    function openGroupMenu() {
        groupMenu.clearMenuItems();
        const n = model.ChildCount;
        for (let i = 0; i < n; ++i) {
            const idx = tasks.makeModelIndex(index, i);
            const item = groupItemComponent.createObject(groupMenu, {
                text: tasks.data(idx, Qt.DisplayRole),
                icon: tasks.data(idx, Qt.DecorationRole),
                childRow: i
            });
            groupMenu.addMenuItem(item);
        }
        groupMenu.openRelative();
    }

    PlasmaExtras.Menu {
        id: groupMenu
        visualParent: button
        placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup
    }
    Component {
        id: groupItemComponent
        PlasmaExtras.MenuItem {
            property int childRow: 0
            onClicked: button.tasks.requestActivate(button.tasks.makeModelIndex(button.index, childRow))
        }
    }

    // ---------------------------------------------------- menu kontekstowe
    function openContextMenu() {
        contextMenu.openRelative();
    }

    PlasmaExtras.Menu {
        id: contextMenu
        visualParent: button
        placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup

        // menu grupy w XP: Kaskadowo, Sąsiadująco poziomo/pionowo, Minimalizuj grupę, Zamknij grupę
        PlasmaExtras.MenuItem {
            text: Str.t("cascade")
            visible: button.isGroup
            onClicked: root.arrange("cascade", button.model.WinIdList)
        }
        PlasmaExtras.MenuItem {
            text: Str.t("tileH")
            visible: button.isGroup
            onClicked: root.arrange("tileh", button.model.WinIdList)
        }
        PlasmaExtras.MenuItem {
            text: Str.t("tileV")
            visible: button.isGroup
            onClicked: root.arrange("tilev", button.model.WinIdList)
        }
        PlasmaExtras.MenuItem {
            text: Str.t("restore")
            icon: "window-restore"
            visible: !button.isGroup
            enabled: button.model.IsMinimized === true || button.model.IsMaximized === true
            onClicked: {
                if (button.model.IsMinimized) {
                    button.tasks.requestToggleMinimized(button.modelIndex);
                } else {
                    button.tasks.requestToggleMaximized(button.modelIndex);
                }
            }
        }
        PlasmaExtras.MenuItem {
            text: Str.t("move")
            visible: !button.isGroup
            enabled: button.model.IsMovable === true && button.model.IsMinimized !== true
            onClicked: button.tasks.requestMove(button.modelIndex)
        }
        PlasmaExtras.MenuItem {
            text: Str.t("size")
            visible: !button.isGroup
            enabled: button.model.IsResizable === true && button.model.IsMaximized !== true
            onClicked: button.tasks.requestResize(button.modelIndex)
        }
        PlasmaExtras.MenuItem {
            text: button.isGroup ? Str.t("minimizeGroup") : Str.t("minimize")
            icon: "window-minimize"
            enabled: button.model.IsMinimizable !== false && button.model.IsMinimized !== true
            onClicked: button.tasks.requestToggleMinimized(button.modelIndex)
        }
        PlasmaExtras.MenuItem {
            text: Str.t("maximize")
            icon: "window-maximize"
            visible: !button.isGroup
            enabled: button.model.IsMaximizable === true && button.model.IsMaximized !== true
            onClicked: button.tasks.requestToggleMaximized(button.modelIndex)
        }
        PlasmaExtras.MenuItem {
            separator: true
        }
        PlasmaExtras.MenuItem {
            readonly property string launcher: String(button.model.LauncherUrlWithoutIcon || "")
            text: Str.t("pinTaskbar")
            icon: "window-pin"
            visible: launcher.endsWith(".desktop")
            onClicked: root.pinLauncher(launcher)
        }
        PlasmaExtras.MenuItem {
            separator: true
        }
        PlasmaExtras.MenuItem {
            text: button.isGroup ? Str.t("closeGroup") : Str.t("close")
            icon: "window-close"
            enabled: button.model.IsClosable !== false
            onClicked: button.tasks.requestClose(button.modelIndex)
        }
    }
}
