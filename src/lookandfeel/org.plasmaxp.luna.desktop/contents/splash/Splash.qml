/*
    Ekran "witaj" po zalogowaniu (jak w Windows XP)
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

import "code/strings.js" as Str

Item {
    id: root

    property int stage

    XpWelcomeBackground {
        anchors.fill: parent
    }

    Text {
        x: welcome.x + Math.max(2, Math.round(root.height * 0.004))
        y: welcome.y + Math.max(2, Math.round(root.height * 0.004))
        text: welcome.text
        font: welcome.font
        color: "#2c4fae"
        opacity: 0.9
    }
    Text {
        id: welcome
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: -parent.width * 0.04
        anchors.verticalCenter: parent.verticalCenter
        text: Str.t("welcome")
        color: "#ffffff"
        font.family: "Trebuchet MS"
        font.italic: true
        font.bold: true
        font.pixelSize: Math.round(root.height * 0.09)
    }
}
