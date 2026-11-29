/*
    Luna - dekoracja okien w stylu Windows XP dla KWin (Plasma 6)
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import org.kde.kwin.decoration

Decoration {
    id: root

    readonly property bool active: decoration.client.active
    readonly property bool maximized: decoration.client.maximized
    readonly property int frame: 4
    readonly property int titleHeight: 30
    readonly property int titleHeightMaximized: 26
    readonly property int currentTitleHeight: maximized ? titleHeightMaximized : titleHeight

    alpha: true

    // oryginalne elementy ramki Luna (instaluje je xp-assets); bez nich rysujemy zapasowo
    readonly property url xpRes: Qt.resolvedUrl("images/xp/")
    readonly property string xpState: active ? "active" : "inactive"
    readonly property bool xp: xpProbe.status === Image.Ready
    Image {
        id: xpProbe
        visible: false
        source: root.xpRes + "title-3-active.png"
    }

    Item {
        id: xpFrame
        anchors.fill: parent
        visible: root.xp

        Image {
            visible: !root.maximized
            x: 0; y: 0
            source: root.xpRes + "top-left-" + root.xpState + ".png"
        }
        Image {
            x: root.maximized ? 0 : 9; y: 0
            width: parent.width - (root.maximized ? 0 : 18)
            height: root.currentTitleHeight
            source: root.xpRes + "title-3-" + root.xpState + ".png"
            fillMode: Image.Stretch
            smooth: false
        }
        Image {
            visible: !root.maximized
            x: parent.width - 9; y: 0
            source: root.xpRes + "top-right-" + root.xpState + ".png"
        }
        Image {
            visible: !root.maximized
            x: 0; y: root.titleHeight
            width: 4; height: parent.height - root.titleHeight - 4
            source: root.xpRes + "left-" + root.xpState + ".png"
            fillMode: Image.TileVertically
        }
        Image {
            visible: !root.maximized
            x: parent.width - 4; y: root.titleHeight
            width: 4; height: parent.height - root.titleHeight - 4
            source: root.xpRes + "right-" + root.xpState + ".png"
            fillMode: Image.TileVertically
        }
        Image {
            visible: !root.maximized
            x: 4; y: parent.height - 4
            width: parent.width - 8; height: 4
            source: root.xpRes + "bottom-" + root.xpState + ".png"
            fillMode: Image.TileHorizontally
        }
        Image {
            visible: !root.maximized
            x: 0; y: parent.height - 5
            source: root.xpRes + "bottom-left-" + root.xpState + ".png"
        }
        Image {
            visible: !root.maximized
            x: parent.width - 5; y: parent.height - 5
            source: root.xpRes + "bottom-right-" + root.xpState + ".png"
        }
    }

    DecorationOptions {
        id: options
        deco: decoration
    }

    Gradient {
        id: activeTitleGradient
        GradientStop { position: 0.000; color: "#0058ee" }
        GradientStop { position: 0.040; color: "#3593ff" }
        GradientStop { position: 0.060; color: "#288eff" }
        GradientStop { position: 0.080; color: "#127dff" }
        GradientStop { position: 0.100; color: "#036ffc" }
        GradientStop { position: 0.140; color: "#0262ee" }
        GradientStop { position: 0.200; color: "#0057e5" }
        GradientStop { position: 0.240; color: "#0054e3" }
        GradientStop { position: 0.560; color: "#0055eb" }
        GradientStop { position: 0.660; color: "#005bf5" }
        GradientStop { position: 0.760; color: "#026afe" }
        GradientStop { position: 0.860; color: "#0062ef" }
        GradientStop { position: 0.920; color: "#0052d6" }
        GradientStop { position: 0.940; color: "#0040ab" }
        GradientStop { position: 1.000; color: "#003092" }
    }
    Gradient {
        id: inactiveTitleGradient
        GradientStop { position: 0.000; color: "#7697e7" }
        GradientStop { position: 0.030; color: "#7e9ee3" }
        GradientStop { position: 0.060; color: "#94afe8" }
        GradientStop { position: 0.080; color: "#97b4e9" }
        GradientStop { position: 0.140; color: "#82a5e4" }
        GradientStop { position: 0.170; color: "#7c9fe2" }
        GradientStop { position: 0.250; color: "#7996de" }
        GradientStop { position: 0.560; color: "#7b99e1" }
        GradientStop { position: 0.810; color: "#82a9e9" }
        GradientStop { position: 0.890; color: "#80a5e7" }
        GradientStop { position: 0.940; color: "#7b96e1" }
        GradientStop { position: 0.970; color: "#7a93df" }
        GradientStop { position: 1.000; color: "#abbae3" }
    }

    // ---------- ramka (lewa, prawa, dolna)
    Item {
        id: frameItem
        anchors.fill: parent
        visible: !root.maximized && !root.xp

        Item {
            id: leftFrame
            x: 0; y: root.titleHeight
            width: root.frame; height: parent.height - root.titleHeight
            Item {
                anchors.fill: parent
                visible: root.active
                Rectangle { x: 0; width: 1; height: parent.height; color: "#0831d9" }
                Rectangle { x: 1; width: 1; height: parent.height; color: "#166aee" }
                Rectangle { x: 2; width: 1; height: parent.height; color: "#0855dd" }
                Rectangle { x: 3; width: 1; height: parent.height; color: "#0055e5" }
            }
            Item {
                anchors.fill: parent
                visible: !root.active
                Rectangle { x: 0; width: 1; height: parent.height; color: "#6582d0" }
                Rectangle { x: 1; width: 1; height: parent.height; color: "#8aa7ec" }
                Rectangle { x: 2; width: 1; height: parent.height; color: "#7d99e1" }
                Rectangle { x: 3; width: 1; height: parent.height; color: "#7a96df" }
            }
        }
        Item {
            id: rightFrame
            x: parent.width - root.frame; y: root.titleHeight
            width: root.frame; height: parent.height - root.titleHeight
            Item {
                anchors.fill: parent
                visible: root.active
                Rectangle { x: parent.width - 1; width: 1; height: parent.height; color: "#00138c" }
                Rectangle { x: parent.width - 2; width: 1; height: parent.height; color: "#001ea0" }
                Rectangle { x: parent.width - 3; width: 1; height: parent.height; color: "#003bda" }
                Rectangle { x: parent.width - 4; width: 1; height: parent.height; color: "#0055e5" }
            }
            Item {
                anchors.fill: parent
                visible: !root.active
                Rectangle { x: parent.width - 1; width: 1; height: parent.height; color: "#4a5fa8" }
                Rectangle { x: parent.width - 2; width: 1; height: parent.height; color: "#5468b8" }
                Rectangle { x: parent.width - 3; width: 1; height: parent.height; color: "#6f8ad8" }
                Rectangle { x: parent.width - 4; width: 1; height: parent.height; color: "#7a96df" }
            }
        }
        Item {
            id: bottomFrame
            x: 0; y: parent.height - root.frame
            width: parent.width; height: root.frame
            Item {
                anchors.fill: parent
                visible: root.active
                Rectangle { y: parent.height - 1; height: 1; width: parent.width; color: "#00138c" }
                Rectangle { y: parent.height - 2; height: 1; width: parent.width; color: "#001ea0" }
                Rectangle { y: parent.height - 3; height: 1; width: parent.width; color: "#003bda" }
                Rectangle { y: parent.height - 4; height: 1; width: parent.width; color: "#0055e5" }
            }
            Item {
                anchors.fill: parent
                visible: !root.active
                Rectangle { y: parent.height - 1; height: 1; width: parent.width; color: "#4a5fa8" }
                Rectangle { y: parent.height - 2; height: 1; width: parent.width; color: "#5468b8" }
                Rectangle { y: parent.height - 3; height: 1; width: parent.width; color: "#6f8ad8" }
                Rectangle { y: parent.height - 4; height: 1; width: parent.width; color: "#7a96df" }
            }
        }
    }

    // ---------- pasek tytułu
    Rectangle {
        id: titleBar
        x: 0; y: 0
        width: parent.width
        height: root.currentTitleHeight
        topLeftRadius: root.maximized ? 0 : 8
        topRightRadius: root.maximized ? 0 : 8
        antialiasing: true
        color: "transparent"
        gradient: root.xp ? null : (root.active ? activeTitleGradient : inactiveTitleGradient)

        // jaśniejsza lewa i ciemniejsza prawa krawędź (jak w Luna)
        Rectangle {
            visible: !root.maximized && !root.xp
            x: 0; y: 7; width: 1; height: parent.height - 7
            color: root.active ? "#3a8cff" : "#a3bbef"
            opacity: 0.8
        }
        Rectangle {
            visible: !root.maximized && !root.xp
            x: parent.width - 1; y: 7; width: 1; height: parent.height - 7
            color: root.active ? "#00138c" : "#5a70b8"
            opacity: 0.8
        }
        // lekki połysk z lewej strony
        Rectangle {
            visible: !root.xp
            anchors.fill: parent
            topLeftRadius: parent.topLeftRadius
            topRightRadius: parent.topRightRadius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, root.active ? 0.10 : 0.06) }
                GradientStop { position: 0.08; color: Qt.rgba(1, 1, 1, 0.0) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
            }
        }

        Item {
            id: titleRow
            anchors.fill: parent
            anchors.topMargin: root.maximized ? 1 : 3

            ButtonGroup {
                id: leftButtonGroup
                spacing: 2
                explicitSpacer: 21
                menuButton: menuButtonComponent
                appMenuButton: helpButtonComponent
                minimizeButton: minimizeButtonComponent
                maximizeButton: maximizeButtonComponent
                keepBelowButton: helpButtonComponent
                keepAboveButton: helpButtonComponent
                helpButton: helpButtonComponent
                shadeButton: helpButtonComponent
                allDesktopsButton: helpButtonComponent
                closeButton: closeButtonComponent
                buttons: options.titleButtonsLeft
                height: 21
                anchors.left: parent.left
                anchors.leftMargin: root.maximized ? 4 : 6
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                id: captionShadow
                x: caption.x + 1
                y: caption.y + 1
                width: caption.width
                height: caption.height
                visible: root.active
                text: caption.text
                font: caption.font
                elide: caption.elide
                verticalAlignment: caption.verticalAlignment
                horizontalAlignment: caption.horizontalAlignment
                textFormat: Text.PlainText
                renderType: Text.NativeRendering
                color: "#0a1883"
                opacity: 0.85
            }
            Text {
                id: caption
                anchors.left: leftButtonGroup.right
                anchors.leftMargin: 5
                anchors.right: rightButtonGroup.left
                anchors.rightMargin: 4
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignLeft
                text: decoration.client.caption
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.family: "Trebuchet MS"
                font.bold: true
                font.pointSize: 10
                renderType: Text.NativeRendering
                color: root.active ? "#ffffff" : "#d8e4f8"
            }

            ButtonGroup {
                id: rightButtonGroup
                spacing: 2
                explicitSpacer: 21
                menuButton: menuButtonComponent
                appMenuButton: helpButtonComponent
                minimizeButton: minimizeButtonComponent
                maximizeButton: maximizeButtonComponent
                keepBelowButton: helpButtonComponent
                keepAboveButton: helpButtonComponent
                helpButton: helpButtonComponent
                shadeButton: helpButtonComponent
                allDesktopsButton: helpButtonComponent
                closeButton: closeButtonComponent
                buttons: options.titleButtonsRight
                height: 21
                anchors.right: parent.right
                anchors.rightMargin: root.maximized ? 2 : 5
                anchors.verticalCenter: parent.verticalCenter
            }

            Component.onCompleted: decoration.installTitleItem(titleRow)
        }
    }

    Component {
        id: menuButtonComponent
        MenuButton {
            width: 16
            height: 21
        }
    }
    Component {
        id: minimizeButtonComponent
        LunaButton { buttonType: DecorationOptions.DecorationButtonMinimize }
    }
    Component {
        id: maximizeButtonComponent
        LunaButton { buttonType: DecorationOptions.DecorationButtonMaximizeRestore }
    }
    Component {
        id: closeButtonComponent
        LunaButton { buttonType: DecorationOptions.DecorationButtonClose }
    }
    Component {
        id: helpButtonComponent
        LunaButton { buttonType: DecorationOptions.DecorationButtonQuickHelp }
    }

    Component.onCompleted: {
        borders.setBorders(root.frame);
        borders.setTitle(root.titleHeight);
        maximizedBorders.setBorders(0);
        maximizedBorders.setTitle(root.titleHeightMaximized);
        extendedBorders.setAllBorders(0);
        padding.setAllBorders(0);
    }
}
