/*
    Okno w stylu "Wyłączanie komputera" / "Wylogowywanie" z Windows XP
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: box

    property string title: ""
    property string cancelText: "Anuluj"
    property string leftLinkText: ""
    property real s: 1
    default property alias buttons: buttonRow.data

    signal cancel()
    signal leftLinkClicked()

    width: Math.round(312 * s)
    height: Math.round(200 * s)

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        color: "transparent"
        border.color: "#002c88"
        border.width: 1
    }

    // pasek tytułu
    Rectangle {
        id: top
        width: parent.width
        height: Math.round(48 * box.s)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#08289c" }
            GradientStop { position: 1.0; color: "#00309c" }
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: Math.round(12 * box.s)
            anchors.verticalCenter: parent.verticalCenter
            text: box.title
            color: "#ffffff"
            font.family: "Trebuchet MS"
            font.pixelSize: Math.round(19 * box.s)
        }
        Image {
            anchors.right: parent.right
            anchors.rightMargin: Math.round(10 * box.s)
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round((xpFlag.status === Image.Ready ? 48 : 34) * box.s)
            height: Math.round((xpFlag.status === Image.Ready ? 40 : 34) * box.s)
            source: xpFlag.status === Image.Ready ? xpFlag.source : Qt.resolvedUrl("images/flag-noshadow.svg")
            opacity: 0.95
        }
    }
    Rectangle {
        y: top.height
        width: parent.width
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#7a98e0" }
            GradientStop { position: 0.4; color: "#e6eeff" }
            GradientStop { position: 1.0; color: "#7a98e0" }
        }
    }

    Image {
        id: xpFlag
        visible: false
        source: Qt.resolvedUrl("images/xp/gina_flag.png")
    }

    // środek z przyciskami
    Rectangle {
        id: middle
        y: top.height + 1
        width: parent.width
        height: parent.height - top.height - bottom.height - 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#5a7edc" }
            GradientStop { position: 0.5; color: "#7896e3" }
            GradientStop { position: 1.0; color: "#5a7edc" }
        }
        Row {
            id: buttonRow
            anchors.centerIn: parent
            anchors.verticalCenterOffset: Math.round(-4 * box.s)
            spacing: Math.round(18 * box.s)
        }
    }

    // dolny pasek z "Anuluj"
    Rectangle {
        id: bottom
        anchors.bottom: parent.bottom
        width: parent.width
        height: Math.round(44 * box.s)
        color: "#00309c"

        Text {
            visible: box.leftLinkText !== ""
            anchors.left: parent.left
            anchors.leftMargin: Math.round(12 * box.s)
            anchors.verticalCenter: parent.verticalCenter
            text: box.leftLinkText
            color: linkArea.containsMouse ? "#ffffff" : "#d8e4f8"
            font.family: "Tahoma"
            font.pixelSize: Math.round(11 * box.s)
            font.underline: linkArea.containsMouse
            MouseArea {
                id: linkArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: box.leftLinkClicked()
            }
        }

        Rectangle {
            id: cancelButton
            anchors.right: parent.right
            anchors.rightMargin: Math.round(12 * box.s)
            anchors.verticalCenter: parent.verticalCenter
            width: Math.round(75 * box.s)
            height: Math.round(23 * box.s)
            radius: 3
            border.color: "#003c74"
            gradient: Gradient {
                GradientStop { position: 0.0; color: cancelArea.pressed ? "#e3e2da" : "#ffffff" }
                GradientStop { position: 0.85; color: cancelArea.pressed ? "#eeede5" : "#ecebe5" }
                GradientStop { position: 1.0; color: "#d6d0c5" }
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: 2
                color: "transparent"
                border.color: "#f8b330"
                border.width: 2
                visible: cancelArea.containsMouse && !cancelArea.pressed
            }
            Text {
                anchors.centerIn: parent
                text: box.cancelText
                font.family: "Tahoma"
                font.pixelSize: Math.round(11 * box.s)
                color: "#000000"
            }
            MouseArea {
                id: cancelArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: box.cancel()
            }
        }
    }
}
