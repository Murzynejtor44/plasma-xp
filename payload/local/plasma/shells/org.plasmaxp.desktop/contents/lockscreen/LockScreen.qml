/*
    Ekran blokady Plasma XP - ekran powitalny Windows XP.
    Jeśli API ekranu blokady się zmieni (aktualizacja Plasmy), ładuje się
    standardowy ekran blokady Plasmy, żeby nigdy nie zablokować użytkownika.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtCore

Item {
    id: root

    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()

    // właściwości odczytywane przez kscreenlocker
    property bool viewVisible: false

    LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    implicitWidth: 800
    implicitHeight: 600

    readonly property url stockUi: StandardPaths.locate(StandardPaths.GenericDataLocation,
        "plasma/shells/org.kde.plasma.desktop/contents/lockscreen/LockScreenUi.qml")

    // sprawdzenie, czy uwierzytelnianie ma znane nam API
    readonly property bool apiOk: typeof authenticator !== "undefined"
        && typeof authenticator.respond === "function"
        && typeof authenticator.startAuthenticating === "function"
        && typeof authenticator.stopAuthenticating === "function"
        && authenticator.hadPrompt !== undefined

    Loader {
        id: ui
        anchors.fill: parent
        focus: true
        source: root.apiOk ? Qt.resolvedUrl("XpLockScreenUi.qml") : root.stockUi
        onStatusChanged: {
            if (status === Loader.Ready) {
                console.info("Plasma XP: ekran blokady:", source);
            }
            if (status === Loader.Error && source !== root.stockUi) {
                console.warn("Plasma XP: ekran blokady XP nie załadował się - używam standardowego");
                source = root.stockUi;
            }
        }
    }
}
