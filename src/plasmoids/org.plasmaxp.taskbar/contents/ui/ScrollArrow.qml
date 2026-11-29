/*
    Strzałka przewijania przycisków paska zadań (gdy okna się nie mieszczą), jak w XP
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: arrow

    property bool up: true
    signal clicked()

    // oryginalne grafiki Luna: przycisk paska przewijania + strzałka (xp-assets)
    readonly property string st: !enabled ? "_inactive" : area.pressed ? "_press" : area.containsMouse ? "_hover" : ""
    Image {
        id: body
        anchors.fill: parent
        anchors { leftMargin: 3; rightMargin: 3; topMargin: 2; bottomMargin: 3 }
        source: Qt.resolvedUrl("../images/xp/scrollbar_vert_button" + arrow.st + ".png")
        fillMode: Image.Stretch
        visible: status === Image.Ready
    }
    BorderImage {
        anchors.fill: parent
        source: Qt.resolvedUrl("../images/xp/scrollbar_vert_button" + arrow.st + "_border.png")
        border { left: 3; top: 2; right: 3; bottom: 3 }
        visible: body.visible
    }
    Image {
        anchors.centerIn: parent
        source: Qt.resolvedUrl("../images/xp/scrollbar_" + (arrow.up ? "up" : "down") + "_glyph"
                               + (arrow.enabled ? "" : "_inactive") + ".png")
        visible: body.visible
    }

    // zapas bez oryginałów
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        visible: !body.visible
        radius: 2
        color: area.pressed ? "#1e52b7" : area.containsMouse ? "#73b6ff" : "#4f95f7"
        opacity: arrow.enabled ? 1 : 0.5
        Canvas {
            anchors.centerIn: parent
            width: 7
            height: 4
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = "#ffffff";
                ctx.beginPath();
                if (arrow.up) {
                    ctx.moveTo(0, height); ctx.lineTo(width, height); ctx.lineTo(width / 2, 0);
                } else {
                    ctx.moveTo(0, 0); ctx.lineTo(width, 0); ctx.lineTo(width / 2, height);
                }
                ctx.closePath();
                ctx.fill();
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: arrow.enabled
        onClicked: arrow.clicked()
    }
}
