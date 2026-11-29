/*
    Pozycja menu Start (lewa i prawa kolumna)
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

import "../code/tools.js" as Tools
import "../code/strings.js" as Str

Item {
    id: item

    property var iconSource: ""
    property int iconSize: 32
    property string title: ""
    property string subtitle: ""
    property bool bold: false
    property bool centered: false
    property bool submenu: false
    property bool highlighted: false
    property url trailingIcon: ""
    property color textColor: Str.c("leftText")

    // menu kontekstowe (prawy przycisk)
    property var itemModel: null
    property string favoriteId: ""
    property var favoritesModel: null
    property var sourceModel: null
    property int sourceIndex: -1
    // plik .desktop programu (albo adres dokumentu) - do przypinania i przeciągania
    readonly property var url: itemModel && itemModel.url ? itemModel.url : ""
    readonly property var baseModel: sourceModel
    readonly property int itemIndex: sourceIndex

    // jak w XP: chwila najechania na inną pozycję zamyka otwarte podmenu
    property bool closesSubmenus: !submenu

    signal triggered
    signal hoverDelay
    signal interactionConcluded

    onHoverDelay: {
        if (closesSubmenus) {
            menuDialog.closeSubMenus();
        }
    }

    onInteractionConcluded: kicker.closeMenu()

    // pozycja wybrana strzałkami (StartMenuDialog.keyItem)
    readonly property bool keyboardFocus: menuDialog.keyItem === item
    readonly property bool hot: mouseArea.containsMouse || highlighted || keyboardFocus

    implicitHeight: Math.max(iconSize + 6, subtitle !== "" ? 38 : 0, labels.implicitHeight + 8)
    Layout.preferredHeight: implicitHeight

    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 2
        anchors.rightMargin: 2
        color: Str.c("hover")
        visible: item.hot
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: item.centered ? 0 : 6
        anchors.rightMargin: 6
        spacing: 6

        Item {
            visible: item.centered
            Layout.fillWidth: true
        }

        Kirigami.Icon {
            visible: item.iconSource !== ""
            Layout.preferredWidth: item.iconSize
            Layout.preferredHeight: item.iconSize
            Layout.alignment: Qt.AlignVCenter
            source: item.iconSource
            animated: false
        }

        ColumnLayout {
            id: labels
            spacing: 0
            Layout.fillWidth: !item.centered
            Layout.alignment: Qt.AlignVCenter
            Text {
                Layout.fillWidth: !item.centered
                text: item.title
                color: item.hot ? Str.c("hoverText") : item.textColor
                font.family: "Tahoma"
                font.pixelSize: 11
                font.bold: item.bold
                elide: Text.ElideRight
                wrapMode: Text.WordWrap
                maximumLineCount: 2
            }
            Text {
                visible: item.subtitle !== ""
                Layout.fillWidth: true
                text: item.subtitle
                color: item.hot ? Str.c("hoverText") : Str.c("subText")
                font.family: "Tahoma"
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        Image {
            visible: item.trailingIcon.toString() !== ""
            source: item.trailingIcon
            Layout.preferredWidth: 20
            Layout.preferredHeight: 20
            sourceSize.width: 40
            sourceSize.height: 40
            Layout.alignment: Qt.AlignVCenter
        }

        // strzałka podmenu
        Canvas {
            visible: item.submenu
            Layout.preferredWidth: 6
            Layout.preferredHeight: 8
            Layout.alignment: Qt.AlignVCenter
            property color c: item.hot ? Str.c("hoverText") : item.textColor
            onCChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = c;
                ctx.beginPath();
                ctx.moveTo(0, 0);
                ctx.lineTo(4, 4);
                ctx.lineTo(0, 8);
                ctx.closePath();
                ctx.fill();
            }
        }

        Item {
            visible: item.centered
            Layout.fillWidth: true
        }
    }

    Timer {
        id: hoverTimer
        interval: 400
        onTriggered: item.hoverDelay()
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onContainsMouseChanged: {
            if (containsMouse) {
                menuDialog.keyItem = null;
                hoverTimer.restart();
            } else {
                hoverTimer.stop();
            }
        }
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                item.openContextMenu(mouse.x, mouse.y);
            } else {
                item.triggered();
            }
        }
    }

    // przeciągnięcie programu na pulpit albo na pasek Szybkie uruchamianie
    DragHandler {
        target: null
        enabled: item.url.toString() !== ""
        onActiveChanged: {
            if (active) {
                dragHelper.startDrag(kicker, item.url, item.iconSource);
            }
        }
    }

    function openContextMenu(x, y) {
        if (!sourceModel) {
            return;
        }
        // lista akcji jest kosztowna - pobierana dopiero przy otwieraniu menu
        const actionList = (itemModel && itemModel.hasActionList) ? itemModel.actionList : [];
        Tools.fillXpActionMenu(i18n, actionMenu, actionList, kicker, item.url, favoriteId);
        if (!actionMenu.actionList || !actionMenu.actionList.length) {
            return;
        }
        actionMenu.visualParent = item;
        actionMenu.delegate = item;
        actionMenu.open(x, y);
    }
}
