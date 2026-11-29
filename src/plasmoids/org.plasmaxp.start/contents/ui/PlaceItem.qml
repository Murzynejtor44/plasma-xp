/*
    Pozycja prawej (niebieskiej) kolumny menu Start
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import "../code/strings.js" as Str

XpMenuItem {
    id: place

    property string iconName: ""
    property string command: ""

    Layout.fillWidth: true
    iconSource: iconName
    iconSize: 24
    textColor: Str.c("rightText")

    onTriggered: {
        if (command !== "") {
            kicker.closeMenu();
            kicker.run(command);
        }
    }
}
