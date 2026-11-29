/*
    Tapeta "Ekran powitalny Windows XP" - tło ekranu logowania Plasma Login.
    Plasma Login ma stały układ (awatary, pole hasła i przyciski zasilania na środku), więc
    tapeta rysuje resztę ekranu powitalnego XP: pasy, poświatę, logo z napisem po lewej
    i podpowiedź w prawym dolnym rogu.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Window

import org.kde.plasma.plasmoid

import "../code/strings.js" as Str

WallpaperItem {
    id: root

    Item {
        id: scene
        anchors.fill: parent
        z: 1000

        readonly property real s: Math.max(1, Math.min(width / 1280, height / 800))

        XpWelcomeBackground {
            anchors.fill: parent
        }

        // logo i napis - w lewej części ekranu, bo środek zajmuje pole logowania
        Column {
            x: Math.round(scene.width * 0.25 - width / 2)
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: Math.round(-20 * scene.s)
            spacing: Math.round(14 * scene.s)

            Image {
                id: xpLogo
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.round(137 * 1.5 * scene.s)
                height: Math.round(86 * 1.5 * scene.s)
                source: "images/xp/logo.png"
                fillMode: Image.PreserveAspectFit
                visible: status === Image.Ready
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Str.t("toBegin")
                color: "#ffffff"
                font.family: "Tahoma"
                font.pixelSize: Math.round(18 * scene.s)
            }
        }

        Text {
            visible: root.configuration?.ShowHint ?? true
            anchors.right: parent.right
            anchors.rightMargin: Math.round(26 * scene.s)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(scene.height * 0.125 / 2 - height / 2)
            horizontalAlignment: Text.AlignRight
            text: Str.t("afterLogon")
            color: "#ffffff"
            font.family: "Tahoma"
            font.pixelSize: Math.round(11 * scene.s)
        }
    }

    // Plasma Login rozmywa tapetę za polem logowania (WallpaperFader rysuje pierwsze dziecko
    // kontenera tapety). Ekran powitalny XP był ostry, więc w oknie tapety Plasma Login
    // (WallpaperWindow ma właściwość "blur") scena idzie nad efekt rozmycia. Na zwykłym
    // pulpicie Plasmy okno nie ma tej właściwości i nic się nie zmienia.
    readonly property var hostWindow: Window.window
    onHostWindowChanged: liftScene()
    function liftScene() {
        const w = hostWindow;
        if (w && w.blur !== undefined && w.contentItem && scene.parent !== w.contentItem) {
            scene.parent = w.contentItem;
            console.log("Plasma XP: tło ekranu powitalnego XP wczytane (logo: " + (xpLogo.status === Image.Ready) + ")");
        }
    }
}
