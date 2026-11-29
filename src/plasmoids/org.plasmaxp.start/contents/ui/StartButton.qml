/*
    Zielony przycisk "start" z paska zadań XP
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import "../code/strings.js" as Str

Item {
    id: button

    readonly property real s: height / 30
    readonly property bool down: kicker.menuOpen || mouseArea.pressed
    readonly property bool hot: mouseArea.containsMouse && !down

    Layout.minimumWidth: Math.round(99 * s)
    Layout.preferredWidth: Math.round(99 * s)
    Layout.maximumWidth: Math.round(99 * s)
    Layout.fillHeight: true

    // oryginalny przycisk Start (ramka 5/2/13/3 px + tło), instaluje xp-assets
    readonly property string xpState: down ? "press_" : (hot ? "hover_" : "")
    Image {
        id: xpBody
        x: Math.round(5 * button.s)
        y: Math.round(2 * button.s)
        width: parent.width - Math.round(18 * button.s)
        height: parent.height - Math.round(5 * button.s)
        source: Qt.resolvedUrl("../images/xp/start_button_" + button.xpState + "body.png")
        fillMode: Image.Stretch
        visible: status === Image.Ready
    }
    BorderImage {
        anchors.fill: parent
        source: Qt.resolvedUrl("../images/xp/start_button_" + button.xpState + "border.png")
        border { left: 5; top: 2; right: 13; bottom: 3 }
        visible: xpBody.visible
    }

    Rectangle {
        id: body
        anchors.fill: parent
        visible: !xpBody.visible
        topRightRadius: 12 * button.s
        bottomRightRadius: 8 * button.s
        antialiasing: true
        gradient: button.down ? pressedGradient : (button.hot ? hotGradient : normalGradient)

        Gradient {
            id: normalGradient
            GradientStop { position: 0.00; color: "#3c8b3c" }
            GradientStop { position: 0.06; color: "#76c96e" }
            GradientStop { position: 0.14; color: "#5cb85a" }
            GradientStop { position: 0.45; color: "#3f9f3f" }
            GradientStop { position: 0.78; color: "#36913a" }
            GradientStop { position: 0.93; color: "#2f842f" }
            GradientStop { position: 1.00; color: "#286f28" }
        }
        Gradient {
            id: hotGradient
            GradientStop { position: 0.00; color: "#47974a" }
            GradientStop { position: 0.06; color: "#8bd981" }
            GradientStop { position: 0.14; color: "#6fc96b" }
            GradientStop { position: 0.45; color: "#4caf4c" }
            GradientStop { position: 0.78; color: "#43a345" }
            GradientStop { position: 0.93; color: "#3a953a" }
            GradientStop { position: 1.00; color: "#317e31" }
        }
        Gradient {
            id: pressedGradient
            GradientStop { position: 0.00; color: "#1f541f" }
            GradientStop { position: 0.12; color: "#2b722b" }
            GradientStop { position: 0.50; color: "#2f812f" }
            GradientStop { position: 1.00; color: "#2c7a2c" }
        }

        // ciemniejsza prawa krawędź - wypukłość przycisku
        Rectangle {
            anchors.fill: parent
            topRightRadius: parent.topRightRadius
            bottomRightRadius: parent.bottomRightRadius
            antialiasing: true
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, button.down ? 0.0 : 0.06) }
                GradientStop { position: 0.80; color: Qt.rgba(0, 0, 0, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.30) }
            }
        }
        // cień wewnętrzny po naciśnięciu
        Rectangle {
            visible: button.down
            x: 0; y: 0; width: parent.width; height: 3 * button.s
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.35) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.0) }
            }
        }
    }

    Image {
        id: flag
        x: Math.round(8 * button.s) + (button.down ? 1 : 0)
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: button.down ? 1 : 0
        width: Math.round(20 * button.s)
        height: width
        source: xpFlag.status === Image.Ready ? xpFlag.source : Qt.resolvedUrl("../images/flag.svg")
        smooth: true
    }

    Image {
        id: xpFlag
        visible: false
        source: Qt.resolvedUrl("../images/xp/start_flag.png")
    }

    Text {
        id: labelShadow
        x: label.x + Math.max(1, Math.round(button.s))
        y: label.y + Math.max(1, Math.round(button.s))
        text: label.text
        font: label.font
        color: "#1b4d18"
        opacity: 0.85
    }
    Text {
        id: label
        anchors.left: flag.right
        anchors.leftMargin: Math.round(4 * button.s)
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: (button.down ? 1 : 0) - Math.round(1 * button.s)
        text: Str.t("start")
        color: "#ffffff"
        // XP: Franklin Gothic Medium kursywa (oryginalna czcionka instalowana przez xp-assets)
        font.family: "Franklin Gothic Medium"
        font.italic: true
        font.pixelSize: Math.round(19 * button.s)
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onPressed: kicker.toggleMenu()
    }
}
