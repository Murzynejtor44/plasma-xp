/*
    Okna "Wyłączanie komputera" i "Wylogowywanie" w stylu Windows XP
    (ładowane przez ksmserver-logout-greeter z powłoki Plasma XP)
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Window

import org.kde.plasma.private.sessions

import "code/strings.js" as Str

Item {
    id: root

    signal logoutRequested()
    signal haltRequested()
    signal haltUpdateRequested()
    signal suspendRequested(int spdMethod)
    signal rebootRequested()
    signal rebootRequested2(int opt)
    signal rebootUpdateRequested()
    signal cancelRequested()
    signal lockScreenRequested()
    signal cancelSoftwareUpdateRequested()

    // "Wyloguj" z menu Start -> okno wylogowania; pozostałe -> okno wyłączania
    readonly property bool logoffMode: sdtype === ShutdownType.ShutdownTypeNone || sdtype === ShutdownType.ShutdownTypeLogout
    readonly property real s: Math.max(1, Math.min(width / 1280, height / 800) * 1.15)
    property bool shiftHeld: false

    SessionManagement {
        id: sessionManagement
    }

    QQC2.Action {
        onTriggered: root.cancelRequested()
        shortcut: "Escape"
    }

    // ekran przygasa jak w XP
    Rectangle {
        id: dim
        anchors.fill: parent
        color: "#000000"
        opacity: 0
        NumberAnimation on opacity {
            from: 0; to: 0.5
            duration: 900
            easing.type: Easing.OutQuad
        }
    }
    MouseArea {
        anchors.fill: parent
        onClicked: root.cancelRequested()
    }

    XpDialogBox {
        id: box
        anchors.centerIn: parent
        s: root.s
        title: root.logoffMode ? Str.t("logOffTitle") : Str.t("turnOffTitle")
        cancelText: Str.t("cancel")
        leftLinkText: (!root.logoffMode && sdtype === ShutdownType.ShutdownTypeDefault && canLogout) ? Str.t("logOff") : ""
        onCancel: root.cancelRequested()
        onLeftLinkClicked: root.logoutRequested()

        focus: true
        Keys.onPressed: event => { root.shiftHeld = (event.modifiers & Qt.ShiftModifier) }
        Keys.onReleased: event => { root.shiftHeld = (event.modifiers & Qt.ShiftModifier) }

        // --- wylogowanie
        XpDialogButton {
            visible: root.logoffMode && sessionManagement.canSwitchUser
            s: root.s
            icon: Qt.resolvedUrl("images/switchuser.svg")
            iconBase: Qt.resolvedUrl("images/xp/gina_switch_user_button")
            text: Str.t("switchUser")
            onClicked: {
                sessionManagement.switchUser();
                root.cancelRequested();
            }
        }
        XpDialogButton {
            id: logoffButton
            visible: root.logoffMode
            s: root.s
            icon: Qt.resolvedUrl("images/logoff.svg")
            iconBase: Qt.resolvedUrl("images/xp/gina_log_off_button")
            text: Str.t("logOff")
            onClicked: root.logoutRequested()
        }

        // --- wyłączanie
        XpDialogButton {
            visible: !root.logoffMode && (spdMethods.SuspendState || spdMethods.HibernateState)
            s: root.s
            icon: Qt.resolvedUrl("images/standby.svg")
            iconBase: Qt.resolvedUrl("images/xp/gina_standby_button")
            // z wciśniętym Shift - hibernacja, jak w XP
            text: (root.shiftHeld && spdMethods.HibernateState) || !spdMethods.SuspendState ? Str.t("hibernate") : Str.t("standBy")
            onClicked: root.suspendRequested((root.shiftHeld && spdMethods.HibernateState) || !spdMethods.SuspendState ? 4 : 2)
        }
        XpDialogButton {
            id: haltButton
            visible: !root.logoffMode && maysd
            s: root.s
            icon: Qt.resolvedUrl("images/turnoff.svg")
            iconBase: Qt.resolvedUrl("images/xp/gina_shutdown_button")
            text: Str.t("shutDown")
            onClicked: softwareUpdatePending ? root.haltUpdateRequested() : root.haltRequested()
        }
        XpDialogButton {
            visible: !root.logoffMode && maysd
            s: root.s
            icon: Qt.resolvedUrl("images/restart.svg")
            iconBase: Qt.resolvedUrl("images/xp/gina_restart_button")
            text: Str.t("restart")
            onClicked: softwareUpdatePending ? root.rebootUpdateRequested() : root.rebootRequested()
        }
    }

    Component.onCompleted: {
        if (root.Window.window) {
            root.Window.window.requestActivate();
        }
        (root.logoffMode ? logoffButton : haltButton).forceActiveFocus();
    }
}
