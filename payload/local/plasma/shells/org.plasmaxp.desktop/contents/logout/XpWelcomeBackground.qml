/*
    Tło ekranu powitalnego XP (logowanie, blokada, "witaj")
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Shapes

Rectangle {
    id: bg

    readonly property real topBandHeight: Math.round(height * 0.105)
    readonly property real bottomBandHeight: Math.round(height * 0.125)
    property bool showDivider: false

    color: "#5a7edc"

    // oryginalne elementy LogonUI (instaluje xp-assets); bez nich - rysowany zapas
    readonly property bool xp: xpLight.status === Image.Ready
    readonly property real s: Math.max(1, Math.min(width / 1280, height / 800))

    Image {
        id: xpLight
        x: 0
        y: bg.topBandHeight
        width: Math.round(219 * bg.s * 1.6)
        height: Math.round(207 * bg.s * 1.6)
        source: Qt.resolvedUrl("images/xp/bglight.png")
        fillMode: Image.Stretch
        visible: status === Image.Ready
    }

    // jasna poświata w lewym górnym rogu
    Shape {
        visible: !bg.xp
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: bg.width * 0.08; centerY: bg.topBandHeight
                centerRadius: bg.width * 0.55
                focalX: centerX; focalY: centerY
                GradientStop { position: 0.0; color: "#97b4ef" }
                GradientStop { position: 0.55; color: "#7290e3" }
                GradientStop { position: 1.0; color: "#5a7edc" }
            }
            startX: 0; startY: 0
            PathLine { x: bg.width; y: 0 }
            PathLine { x: bg.width; y: bg.height }
            PathLine { x: 0; y: bg.height }
            PathLine { x: 0; y: 0 }
        }
    }

    // górny pas
    Rectangle {
        id: topBand
        width: parent.width
        height: bg.topBandHeight
        color: "#00309c"
    }
    Image {
        y: topBand.height
        width: parent.width
        height: Math.max(2, Math.round(2 * bg.s))
        source: Qt.resolvedUrl("images/xp/hsepa.png")
        fillMode: Image.Stretch
        visible: bg.xp
    }
    Rectangle {
        visible: !bg.xp
        y: topBand.height
        width: parent.width
        height: Math.max(2, Math.round(bg.height * 0.003))
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#5a7edc" }
            GradientStop { position: 0.25; color: "#c6d5f6" }
            GradientStop { position: 0.55; color: "#7a98e0" }
            GradientStop { position: 1.0; color: "#5a7edc" }
        }
    }

    // pionowy separator (ekran logowania)
    Image {
        visible: bg.showDivider && bg.xp
        x: Math.round(bg.width * 0.5)
        y: bg.topBandHeight + bg.height * 0.10
        width: 1
        height: bg.height - bg.topBandHeight - bg.bottomBandHeight - bg.height * 0.20
        source: Qt.resolvedUrl("images/xp/vsep.png")
        fillMode: Image.Stretch
    }
    Rectangle {
        visible: bg.showDivider && !bg.xp
        x: Math.round(bg.width * 0.5)
        y: bg.topBandHeight + bg.height * 0.10
        width: 1
        height: bg.height - bg.topBandHeight - bg.bottomBandHeight - bg.height * 0.20
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#005a7edc" }
            GradientStop { position: 0.5; color: "#e4ebfa" }
            GradientStop { position: 1.0; color: "#005a7edc" }
        }
    }

    // dolny pas z pomarańczową linią
    Rectangle {
        id: bottomBand
        anchors.bottom: parent.bottom
        width: parent.width
        height: bg.bottomBandHeight
        color: "#00309c"
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#3733ac" }
            GradientStop { position: 0.15; color: "#3733ac" }
            GradientStop { position: 1.0; color: "#00309c" }
        }
    }
    Image {
        visible: bg.xp
        anchors.bottom: bottomBand.top
        width: parent.width
        height: Math.max(3, Math.round(3 * bg.s))
        source: Qt.resolvedUrl("images/xp/hsepb.png")
        fillMode: Image.Stretch
    }
    Rectangle {
        visible: !bg.xp
        anchors.bottom: bottomBand.top
        width: parent.width
        height: Math.max(2, Math.round(bg.height * 0.003))
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#003399" }
            GradientStop { position: 0.30; color: "#f99736" }
            GradientStop { position: 0.70; color: "#fbb963" }
            GradientStop { position: 1.0; color: "#003399" }
        }
    }
}
