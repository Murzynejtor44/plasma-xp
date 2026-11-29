#!/usr/bin/env python3
"""Generuje dekorację okien KWin w QML: kwin4_decoration_qml_luna.

Pasek tytułu, ramka i przyciski w stylu Luna (niebieski).
"""
import json
import os
from xpcommon import (LOCAL, TITLE_ACTIVE, TITLE_INACTIVE, FRAME_ACTIVE_LEFT, FRAME_ACTIVE_RIGHT,
                      FRAME_INACTIVE_LEFT, FRAME_INACTIVE_RIGHT, qml_stops, write)

PKG = os.path.join(LOCAL, "kwin", "decorations", "kwin4_decoration_qml_luna")

# ---------------------------------------------------------------- przyciski
BLUE = {
    "normal": dict(a="#2257de", b="#4f8ef7", glow="#a9cbff", glow_op=0.75, rim="#7fb0ff"),
    "hover": dict(a="#3a74f2", b="#6eaaff", glow="#d2e6ff", glow_op=0.9, rim="#a6c9ff"),
    "pressed": dict(a="#0f3aa8", b="#2357c9", glow="#4f84e8", glow_op=0.35, rim="#1b46b2"),
}
RED = {
    "normal": dict(a="#c13a17", b="#e2694a", glow="#ffb79e", glow_op=0.75, rim="#f19a80"),
    "hover": dict(a="#d84c27", b="#f4876a", glow="#ffd2c2", glow_op=0.9, rim="#ffb8a2"),
    "pressed": dict(a="#a12a0c", b="#bc3d1b", glow="#e0623f", glow_op=0.35, rim="#a83514"),
}

GLYPHS = {
    # minimalizuj: gruba belka przy dolnej krawędzi
    "min": '<rect x="5" y="13" width="7" height="3"/>',
    # maksymalizuj: okienko z grubym górnym paskiem
    "max": '<path fill-rule="evenodd" d="M5 5h11v11H5z M6 8h9v7H6z"/>',
    # przywróć: dwa okienka
    "restore": ('<path fill-rule="evenodd" d="M8 4h8v8h-3v-1h2V7H9v1H8z"/>'
                '<path fill-rule="evenodd" d="M5 8h8v8H5z M6 11h6v4H6z"/>'),
    # zamknij: gruby X
    "close": ('<path d="M6.2 5 L10.5 9.3 L14.8 5 L16 6.2 L11.7 10.5 L16 14.8 L14.8 16 L10.5 11.7 '
              'L6.2 16 L5 14.8 L9.3 10.5 L5 6.2 Z"/>'),
    # pomoc: znak zapytania
    "help": ('<path d="M7.5 7.2 C7.5 5.2 9 4.5 10.6 4.5 C12.4 4.5 13.8 5.5 13.8 7.3 C13.8 8.9 12.6 9.5 '
             '11.9 10.1 C11.3 10.6 11.3 11 11.3 12 L9.6 12 C9.6 10.6 9.8 9.9 10.8 9.1 C11.6 8.5 12 8.2 '
             '12 7.4 C12 6.6 11.4 6.1 10.6 6.1 C9.7 6.1 9.2 6.7 9.2 7.6 Z M9.5 13.2h2v2.2h-2z"/>'),
}


def button_svg(glyph, pal, disabled=False):
    p = pal
    gop = 0.45 if disabled else 1.0
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="21" height="21" viewBox="0 0 21 21">
<defs>
 <linearGradient id="base" x1="0" y1="0" x2="1" y2="1">
  <stop offset="0" stop-color="{p['a']}"/><stop offset="1" stop-color="{p['b']}"/>
 </linearGradient>
 <radialGradient id="glow" cx="0.78" cy="0.82" r="0.75">
  <stop offset="0" stop-color="{p['glow']}" stop-opacity="{p['glow_op']}"/>
  <stop offset="1" stop-color="{p['glow']}" stop-opacity="0"/>
 </radialGradient>
 <linearGradient id="sheen" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0" stop-color="#ffffff" stop-opacity="0.28"/>
  <stop offset="0.45" stop-color="#ffffff" stop-opacity="0"/>
 </linearGradient>
</defs>
<rect x="0.5" y="0.5" width="20" height="20" rx="3" ry="3" fill="url(#base)"/>
<rect x="0.5" y="0.5" width="20" height="20" rx="3" ry="3" fill="url(#glow)"/>
<rect x="1.5" y="1.5" width="18" height="18" rx="2" ry="2" fill="url(#sheen)"/>
<rect x="1.5" y="1.5" width="18" height="18" rx="2" ry="2" fill="none" stroke="{p['rim']}" stroke-opacity="0.55"/>
<rect x="0.5" y="0.5" width="20" height="20" rx="3" ry="3" fill="none" stroke="#ffffff"/>
<g fill="#ffffff" fill-opacity="{gop}">{glyph}</g>
</svg>
'''


def gen_buttons():
    out = os.path.join(PKG, "contents", "ui", "buttons")
    for name, glyph in GLYPHS.items():
        pals = RED if name == "close" else BLUE
        for state, pal in pals.items():
            write(os.path.join(out, f"{name}-{state}.svg"), button_svg(glyph, pal))
        write(os.path.join(out, f"{name}-disabled.svg"), button_svg(glyph, pals["normal"], disabled=True))


# ---------------------------------------------------------------- QML
def column_rects(colors, side):
    """Prostokąty 1px tworzące ramkę boczną (kolejność od zewnątrz)."""
    rects = []
    for i, c in enumerate(colors):
        if side == "left":
            rects.append(f'Rectangle {{ x: {i}; width: 1; height: parent.height; color: "{c}" }}')
        elif side == "right":
            rects.append(f'Rectangle {{ x: parent.width - {i + 1}; width: 1; height: parent.height; color: "{c}" }}')
        else:  # bottom
            rects.append(f'Rectangle {{ y: parent.height - {i + 1}; height: 1; width: parent.width; color: "{c}" }}')
    return "\n                ".join(rects)


MAIN_QML = r'''/*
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
%ACTIVE_STOPS%
    }
    Gradient {
        id: inactiveTitleGradient
%INACTIVE_STOPS%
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
                %ACTIVE_LEFT%
            }
            Item {
                anchors.fill: parent
                visible: !root.active
                %INACTIVE_LEFT%
            }
        }
        Item {
            id: rightFrame
            x: parent.width - root.frame; y: root.titleHeight
            width: root.frame; height: parent.height - root.titleHeight
            Item {
                anchors.fill: parent
                visible: root.active
                %ACTIVE_RIGHT%
            }
            Item {
                anchors.fill: parent
                visible: !root.active
                %INACTIVE_RIGHT%
            }
        }
        Item {
            id: bottomFrame
            x: 0; y: parent.height - root.frame
            width: parent.width; height: root.frame
            Item {
                anchors.fill: parent
                visible: root.active
                %ACTIVE_BOTTOM%
            }
            Item {
                anchors.fill: parent
                visible: !root.active
                %INACTIVE_BOTTOM%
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
'''

BUTTON_QML = r'''/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import org.kde.kwin.decoration

DecorationButton {
    id: button
    width: 21
    height: 21

    readonly property string kind: {
        switch (button.buttonType) {
        case DecorationOptions.DecorationButtonMinimize: return "min";
        case DecorationOptions.DecorationButtonMaximizeRestore: return decoration.client.maximized ? "restore" : "max";
        case DecorationOptions.DecorationButtonClose: return "close";
        default: return "help";
        }
    }
    readonly property string visualState: !button.enabled ? "disabled"
        : (button.pressed && button.hovered) ? "pressed"
        : button.hovered ? "hover" : "normal"

    // oryginalne przyciski Luna: hide/maximize/maximize-toggled/close × active/inactive/prelight/pressed
    readonly property string xpName: {
        switch (button.buttonType) {
        case DecorationOptions.DecorationButtonMinimize: return "hide";
        case DecorationOptions.DecorationButtonMaximizeRestore: return decoration.client.maximized ? "maximize-toggled" : "maximize";
        case DecorationOptions.DecorationButtonClose: return "close";
        default: return "";
        }
    }
    readonly property string xpState: (button.pressed && button.hovered) ? "pressed"
        : button.hovered ? "prelight" : (decoration.client.active ? "active" : "inactive")
    Image {
        id: xpImage
        y: -1
        visible: status === Image.Ready && button.xpName !== ""
        source: button.xpName !== "" ? Qt.resolvedUrl("images/xp/" + button.xpName + "-" + button.xpState + ".png") : ""
        opacity: button.enabled ? 1.0 : 0.5
    }
    Image {
        visible: !xpImage.visible
        anchors.fill: parent
        source: Qt.resolvedUrl("buttons/" + button.kind + "-" + button.visualState + ".svg")
        sourceSize.width: width
        sourceSize.height: height
        smooth: true
        opacity: decoration.client.active || button.hovered ? 1.0 : 0.62
    }
}
'''


def gen_qml():
    q = MAIN_QML
    q = q.replace("%ACTIVE_STOPS%", qml_stops(TITLE_ACTIVE, "        "))
    q = q.replace("%INACTIVE_STOPS%", qml_stops(TITLE_INACTIVE, "        "))
    q = q.replace("%ACTIVE_LEFT%", column_rects(FRAME_ACTIVE_LEFT, "left"))
    q = q.replace("%INACTIVE_LEFT%", column_rects(FRAME_INACTIVE_LEFT, "left"))
    q = q.replace("%ACTIVE_RIGHT%", column_rects(FRAME_ACTIVE_RIGHT, "right"))
    q = q.replace("%INACTIVE_RIGHT%", column_rects(FRAME_INACTIVE_RIGHT, "right"))
    q = q.replace("%ACTIVE_BOTTOM%", column_rects(FRAME_ACTIVE_RIGHT, "bottom"))
    q = q.replace("%INACTIVE_BOTTOM%", column_rects(FRAME_INACTIVE_RIGHT, "bottom"))
    write(os.path.join(PKG, "contents", "ui", "main.qml"), q)
    write(os.path.join(PKG, "contents", "ui", "LunaButton.qml"), BUTTON_QML)
    meta = {
        "KPackageStructure": "KWin/Decoration",
        "KPlugin": {
            "Authors": [{"Name": "Plasma XP"}],
            "Description": "Windows XP Luna (niebieski)",
            "Description[pl]": "Windows XP Luna (niebieski)",
            "Id": "kwin4_decoration_qml_luna",
            "License": "GPL",
            "Name": "Luna XP",
        },
    }
    write(os.path.join(PKG, "metadata.json"), json.dumps(meta, indent=4, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    gen_buttons()
    gen_qml()
    print("dekoracja:", PKG)
