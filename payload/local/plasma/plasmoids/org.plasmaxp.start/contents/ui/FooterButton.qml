/*
    Przyciski "Wyloguj" i "Wyłącz komputer" w stopce menu Start
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: btn

    property string text: ""
    property url icon: ""
    property url hoverIcon: ""
    signal clicked

    width: row.implicitWidth + 10
    height: 30

    Rectangle {
        anchors.fill: parent
        radius: 3
        color: "#ffffff"
        opacity: mouseArea.pressed ? 0.12 : 0.22
        visible: mouseArea.containsMouse && btn.hoverIcon.toString() === ""
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4

        Image {
            source: mouseArea.containsMouse && btn.hoverIcon.toString() !== "" ? btn.hoverIcon : btn.icon
            width: 24
            height: 24
            sourceSize.width: 48
            sourceSize.height: 48
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: btn.text
            color: "#ffffff"
            font.family: "Tahoma"
            font.pixelSize: 11
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        onClicked: btn.clicked()
    }
}
