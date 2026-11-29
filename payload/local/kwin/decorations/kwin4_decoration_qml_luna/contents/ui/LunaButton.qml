/*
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
