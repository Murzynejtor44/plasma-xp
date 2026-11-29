/*
    Duży przycisk z ikoną i podpisem (Stan wstrzymania / Wyłącz / Uruchom ponownie)
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: btn

    property url icon
    // oryginalne przyciski XP (np. ".../images/xp/gina_shutdown_button") ze stanami _hover/_press
    property string iconBase: ""
    property string text: ""
    property real s: 1
    signal clicked()

    width: Math.round(76 * s)
    height: Math.round(78 * s)
    activeFocusOnTab: true

    Keys.onReturnPressed: btn.clicked()
    Keys.onEnterPressed: btn.clicked()
    Keys.onSpacePressed: btn.clicked()

    Image {
        id: img
        anchors.horizontalCenter: parent.horizontalCenter
        y: (area.pressed ? 1 : 0)
        width: Math.round((xpProbe.status === Image.Ready ? 32 : 36) * btn.s)
        height: width
        source: xpProbe.status === Image.Ready
            ? btn.iconBase + (area.pressed ? "_press" : (area.containsMouse || btn.activeFocus) ? "_hover" : "") + ".png"
            : btn.icon
    }
    Image {
        id: xpProbe
        visible: false
        source: btn.iconBase !== "" ? btn.iconBase + ".png" : ""
    }
    Rectangle {
        // poświata przy najechaniu
        anchors.centerIn: img
        width: img.width + 6
        height: width
        radius: 8
        color: "#ffffff"
        opacity: xpProbe.status !== Image.Ready && (area.containsMouse || btn.activeFocus) ? 0.25 : 0
        z: -1
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: img.bottom
        anchors.topMargin: Math.round(6 * btn.s)
        width: parent.width + Math.round(16 * btn.s)
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: btn.text
        color: "#ffffff"
        font.family: "Tahoma"
        font.pixelSize: Math.round(11 * btn.s)
        font.underline: btn.activeFocus
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: btn.clicked()
    }
}
