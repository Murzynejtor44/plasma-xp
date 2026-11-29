/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import "../code/strings.js" as Str
import QtQuick.Layouts

Item {
    id: sep
    property bool dark: false
    implicitHeight: 9
    Layout.preferredHeight: 9

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: 8
        width: parent.width - 16
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: sep.dark ? Str.c("sepDark") : Str.c("sepLight") }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}
