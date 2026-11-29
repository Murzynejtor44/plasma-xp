/*
    Ekran blokady w stylu ekranu powitalnego Windows XP.
    Logika uwierzytelniania odpowiada standardowemu LockScreenUi.qml z Plasmy 6.8.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import QtCore

import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.kscreenlocker as ScreenLocker
import org.kde.plasma.private.sessions
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator

import "code/strings.js" as Str

Item {
    id: lockScreenUi

    readonly property real s: Math.max(1, Math.min(width / 1280, height / 800))
    // logowanie bez hasła (konto bez hasła) - pokaż przycisk "Odblokuj"
    property bool noPasswordMode: false
    property string pendingPassword

    function handleMessage(msg) {
        if (!msg) {
            return;
        }
        if (!root.notification) {
            root.notification += msg;
        } else if (root.notification.includes(msg)) {
            root.notificationRepeated();
        } else {
            root.notification += "\n" + msg;
        }
        lockScreenRoot.uiVisible = true;
        notificationRemoveTimer.restart();
    }

    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind != 0) { // błędy uwierzytelniania nieinteraktywnego (odcisk palca itp.)
                return;
            }
            lockScreenUi.handleMessage(Str.t("wrongPassword"));
            root.clearPassword();
            authenticator.startAuthenticating();
            shake.start();
        }
        function onSucceeded() {
            // zatrzymuje oczekujące procesy uwierzytelniania (timeouty itd.)
            authenticator.stopAuthenticating();
            if (authenticator.hadPrompt) {
                Qt.quit();
            } else {
                lockScreenUi.noPasswordMode = true;
            }
        }
        function onInfoMessageChanged() {
            lockScreenUi.handleMessage(authenticator.infoMessage);
        }
        function onErrorMessageChanged() {
            lockScreenUi.handleMessage(authenticator.errorMessage);
        }
        function onPromptChanged() {
            lockScreenUi.handleMessage(authenticator.prompt);
        }
        function onPromptForSecretChanged() {
            passwordBox.forceActiveFocus();
        }
    }

    SessionManagement {
        id: sessionManagement
    }

    KeyboardIndicator.KeyState {
        id: capsLockState
        key: Qt.Key_CapsLock
    }

    Connections {
        target: sessionManagement
        function onAboutToSuspend() {
            root.clearPassword();
        }
    }

    function startLogin() {
        lockScreenRoot.uiVisible = true;
        const password = passwordBox.text;
        goButton.forceActiveFocus();
        if (authenticator.pamTimeout) {
            lockScreenUi.pendingPassword = password;
            passwordRow.enabled = false;
        } else {
            authenticator.respond(password);
        }
    }

    Connections {
        target: authenticator
        ignoreUnknownSignals: true
        function onPamTimeoutChanged() {
            if (!authenticator.pamTimeout && lockScreenUi.pendingPassword.length > 0) {
                authenticator.respond(lockScreenUi.pendingPassword);
                lockScreenUi.pendingPassword = "";
                passwordRow.enabled = true;
            }
        }
    }

    Timer {
        id: notificationRemoveTimer
        interval: 6000
        onTriggered: root.notification = ""
    }

    MouseArea {
        id: lockScreenRoot

        property bool uiVisible: false

        anchors.fill: parent
        hoverEnabled: true
        onPressed: uiVisible = true
        onPositionChanged: uiVisible = true
        onUiVisibleChanged: {
            authenticator.startAuthenticating();
            if (uiVisible) {
                if (Window.window) {
                    Window.window.requestActivate();
                }
                passwordBox.forceActiveFocus();
            }
        }

        Timer { // podtrzymuje działanie uwierzytelniania, gdy ekran jest aktywny
            interval: 1000
            running: !authenticator.unlocked && lockScreenRoot.uiVisible
            repeat: true
            onTriggered: authenticator.startAuthenticating()
        }

        ScreenLocker.ActiveScreenMonitor {
            lockscreenState: ScreenLocker.LockscreenState
            window: lockScreenRoot.Window.window
            onActiveChanged: {
                if (!active) {
                    lockScreenRoot.uiVisible = false;
                }
            }
        }

        Keys.onEscapePressed: {
            // Escape wygasza ekran (kscreenlocker) - schowaj też hasło
            if (uiVisible) {
                uiVisible = false;
                root.clearPassword();
            }
        }
        Keys.onPressed: event => {
            uiVisible = true;
            event.accepted = false;
        }

        XpWelcomeBackground {
            anchors.fill: parent
            showDivider: true
        }

        // ------------------------------------------------- lewa połowa: logo
        Column {
            anchors.right: parent.horizontalCenter
            anchors.rightMargin: Math.round(36 * lockScreenUi.s)
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: Math.round(-20 * lockScreenUi.s)
            spacing: Math.round(14 * lockScreenUi.s)

            Image {
                id: xpLogo
                anchors.right: parent.right
                width: Math.round(137 * 1.5 * lockScreenUi.s)
                height: Math.round(86 * 1.5 * lockScreenUi.s)
                source: Qt.resolvedUrl("images/xp/logo.png")
                fillMode: Image.PreserveAspectFit
                visible: status === Image.Ready
            }
            Item {
                id: logo
                visible: !xpLogo.visible
                anchors.right: parent.right
                width: flagImage.width + Math.round(8 * lockScreenUi.s) + wordmark.width
                height: flagImage.height
                Image {
                    id: flagImage
                    width: Math.round(84 * lockScreenUi.s)
                    height: width
                    sourceSize.width: width * 2
                    sourceSize.height: height * 2
                    source: Qt.resolvedUrl("images/flag.svg")
                }
                Item {
                    id: wordmark
                    x: flagImage.width + Math.round(8 * lockScreenUi.s)
                    anchors.verticalCenter: parent.verticalCenter
                    width: windowsText.implicitWidth
                    height: windowsText.implicitHeight + xpText.implicitHeight * 0.6
                    Text {
                        id: windowsText
                        text: "Windows"
                        color: "#ffffff"
                        font.family: "Trebuchet MS"
                        font.bold: true
                        font.pixelSize: Math.round(34 * lockScreenUi.s)
                    }
                    Text {
                        id: xpText
                        anchors.right: parent.right
                        y: windowsText.implicitHeight * 0.62
                        text: "xp"
                        color: "#ff8c1a"
                        font.family: "Trebuchet MS"
                        font.italic: true
                        font.bold: true
                        font.pixelSize: Math.round(30 * lockScreenUi.s)
                    }
                }
            }
            Text {
                anchors.right: parent.right
                text: Str.t("toBegin")
                color: "#ffffff"
                font.family: "Tahoma"
                font.pixelSize: Math.round(18 * lockScreenUi.s)
            }
        }

        // ------------------------------------------------- prawa połowa: konto
        Item {
            id: tile
            x: Math.round(parent.width / 2 + 24 * lockScreenUi.s)
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: Math.round(-20 * lockScreenUi.s)
            width: Math.round(380 * lockScreenUi.s)
            height: Math.round(92 * lockScreenUi.s)

            // zaznaczenie kafelka - oryginalne tło LogonUI albo rysowany zapas
            Image {
                id: xpSel
                anchors.fill: parent
                source: Qt.resolvedUrl("images/xp/usersel.png")
                fillMode: Image.Stretch
                visible: status === Image.Ready
            }
            Rectangle {
                visible: !xpSel.visible
                anchors.fill: parent
                radius: Math.round(8 * lockScreenUi.s)
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#0d3db3" }
                    GradientStop { position: 0.75; color: "#5a7edc" }
                    GradientStop { position: 1.0; color: "#005a7edc" }
                }
            }

            Rectangle {
                id: picture
                x: Math.round(8 * lockScreenUi.s)
                y: Math.round(8 * lockScreenUi.s)
                width: Math.round(54 * lockScreenUi.s)
                height: width
                radius: Math.round(4 * lockScreenUi.s)
                color: xpSel.visible ? "transparent" : "#ffffff"
                border.color: xpSel.visible ? "transparent" : "#f9c54a"
                border.width: Math.max(2, Math.round(2 * lockScreenUi.s))
                BorderImage {
                    anchors.fill: parent
                    anchors.margins: -Math.round(3 * lockScreenUi.s)
                    visible: xpSel.visible
                    source: Qt.resolvedUrl("images/xp/tilehot.png")
                    border { left: 5; top: 5; right: 5; bottom: 5 }
                    z: 1
                }
                Image {
                    anchors.fill: parent
                    anchors.margins: parent.border.width + 1
                    sourceSize.width: 128
                    sourceSize.height: 128
                    fillMode: Image.PreserveAspectCrop
                    source: kscreenlocker_userImage !== ""
                        ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/")
                        : (xpSel.visible ? Qt.resolvedUrl("images/xp/userpic.png") : Qt.resolvedUrl("images/user.svg"))
                }
            }

            Column {
                anchors.left: picture.right
                anchors.leftMargin: Math.round(10 * lockScreenUi.s)
                y: Math.round(10 * lockScreenUi.s)
                spacing: Math.round(4 * lockScreenUi.s)

                Text {
                    text: kscreenlocker_userName
                    color: "#ffffff"
                    font.family: "Tahoma"
                    font.pixelSize: Math.round(18 * lockScreenUi.s)
                }
                Text {
                    visible: !lockScreenUi.noPasswordMode
                    text: Str.t("typePassword")
                    color: "#ffffff"
                    font.family: "Tahoma"
                    font.pixelSize: Math.round(13 * lockScreenUi.s)
                }
                Row {
                    id: passwordRow
                    visible: !lockScreenUi.noPasswordMode
                    spacing: Math.round(6 * lockScreenUi.s)

                    PlasmaExtras.PasswordField {
                        id: passwordBox
                        width: Math.round(170 * lockScreenUi.s)
                        height: Math.round(24 * lockScreenUi.s)
                        font.family: "Tahoma"
                        font.pixelSize: Math.round(13 * lockScreenUi.s)
                        text: PasswordSync.password
                        placeholderText: ""
                        focus: true
                        background: Item {
                            BorderImage {
                                id: xpEntry
                                anchors.fill: parent
                                source: Qt.resolvedUrl("images/xp/entry.png")
                                border { left: 2; top: 2; right: 5; bottom: 5 }
                                visible: status === Image.Ready
                            }
                            Rectangle {
                                anchors.fill: parent
                                visible: !xpEntry.visible
                                color: "#ffffff"
                                border.color: "#7f9db9"
                            }
                        }
                        cursorVisible: visible
                        // pierwsze naciśnięcie klawisza uruchamia uwierzytelnianie (jak w Plasmie)
                        onTextChanged: lockScreenRoot.uiVisible = true
                        onAccepted: lockScreenUi.startLogin()
                        Connections {
                            target: root
                            function onClearPassword() {
                                passwordBox.forceActiveFocus();
                                passwordBox.text = "";
                                passwordBox.text = Qt.binding(() => PasswordSync.password);
                            }
                        }
                    }
                    Binding {
                        target: PasswordSync
                        property: "password"
                        value: passwordBox.text
                    }

                    // zielona strzałka "dalej"
                    Rectangle {
                        id: goButton
                        width: Math.round((xpGo.visible ? 26 : 24) * lockScreenUi.s)
                        height: width
                        radius: Math.round(4 * lockScreenUi.s)
                        border.color: xpGo.visible ? "transparent" : "#ffffff"
                        border.width: 1
                        activeFocusOnTab: true
                        color: "transparent"
                        Image {
                            id: xpGo
                            anchors.fill: parent
                            z: 2
                            source: Qt.resolvedUrl(goArea.containsMouse ? "images/xp/gobtna.png" : "images/xp/gobtn.png")
                            visible: status === Image.Ready
                        }
                        gradient: xpGo.visible ? null : goGradient
                        Gradient {
                            id: goGradient
                            GradientStop { position: 0.0; color: goArea.pressed ? "#2c8a1c" : "#7dd46a" }
                            GradientStop { position: 1.0; color: goArea.pressed ? "#3f9e2c" : "#2c8a1c" }
                        }
                        Canvas {
                            anchors.fill: parent
                            visible: !xpGo.visible
                            onPaint: {
                                const ctx = getContext("2d");
                                ctx.reset();
                                ctx.fillStyle = "#ffffff";
                                ctx.beginPath();
                                const w = width, h = height;
                                ctx.moveTo(w * 0.22, h * 0.40);
                                ctx.lineTo(w * 0.52, h * 0.40);
                                ctx.lineTo(w * 0.52, h * 0.24);
                                ctx.lineTo(w * 0.80, h * 0.50);
                                ctx.lineTo(w * 0.52, h * 0.76);
                                ctx.lineTo(w * 0.52, h * 0.60);
                                ctx.lineTo(w * 0.22, h * 0.60);
                                ctx.closePath();
                                ctx.fill();
                            }
                        }
                        MouseArea {
                            id: goArea
                            anchors.fill: parent
                            hoverEnabled: true
                            z: 3
                            onClicked: lockScreenUi.startLogin()
                        }
                        Keys.onReturnPressed: lockScreenUi.startLogin()
                        Keys.onEnterPressed: lockScreenUi.startLogin()
                    }
                }

                PlasmaComponents3.Button {
                    visible: lockScreenUi.noPasswordMode
                    text: Str.t("unlock")
                    icon.name: "unlock"
                    focus: visible
                    onClicked: Qt.quit()
                    Keys.onEnterPressed: clicked()
                    Keys.onReturnPressed: clicked()
                }
            }

            SequentialAnimation {
                id: shake
                NumberAnimation { target: passwordRow; property: "x"; to: -10; duration: 50 }
                NumberAnimation { target: passwordRow; property: "x"; to: 10; duration: 70 }
                NumberAnimation { target: passwordRow; property: "x"; to: -6; duration: 60 }
                NumberAnimation { target: passwordRow; property: "x"; to: 0; duration: 50 }
            }
        }

        // ------------------------------------------- dymek z komunikatem (jak w XP)
        Rectangle {
            id: balloon
            readonly property string message: {
                const parts = [];
                if (capsLockState.locked) {
                    parts.push(Str.t("capsLock"));
                }
                if (root.notification) {
                    parts.push(root.notification);
                }
                return parts.join("\n");
            }
            visible: message !== "" && lockScreenRoot.uiVisible
            x: tile.x + Math.round(70 * lockScreenUi.s)
            y: tile.y + tile.height + Math.round(10 * lockScreenUi.s)
            width: Math.min(Math.round(330 * lockScreenUi.s), balloonText.implicitWidth + Math.round(24 * lockScreenUi.s))
            height: balloonText.implicitHeight + Math.round(16 * lockScreenUi.s)
            radius: Math.round(7 * lockScreenUi.s)
            color: "#ffffe1"
            border.color: "#000000"
            Canvas {
                // ogonek dymka
                x: Math.round(20 * lockScreenUi.s)
                y: -height + 1
                width: Math.round(14 * lockScreenUi.s)
                height: Math.round(10 * lockScreenUi.s)
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    ctx.fillStyle = "#ffffe1";
                    ctx.strokeStyle = "#000000";
                    ctx.beginPath();
                    ctx.moveTo(0, height);
                    ctx.lineTo(width * 0.2, 0);
                    ctx.lineTo(width, height);
                    ctx.fill();
                    ctx.stroke();
                }
            }
            Text {
                id: balloonText
                anchors.centerIn: parent
                width: Math.min(implicitWidth, Math.round(306 * lockScreenUi.s))
                text: balloon.message
                wrapMode: Text.WordWrap
                color: "#000000"
                font.family: "Tahoma"
                font.pixelSize: Math.round(11 * lockScreenUi.s)
            }
        }

        // ------------------------------------------------- dolny pasek
        Row {
            id: offRow
            anchors.left: parent.left
            anchors.leftMargin: Math.round(22 * lockScreenUi.s)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(parent.height * 0.125 / 2 - 14 * lockScreenUi.s)
            spacing: Math.round(8 * lockScreenUi.s)
            visible: sessionManagement.canSuspend || sessionManagement.canHibernate || sessionManagement.canSwitchUser

            Image {
                width: Math.round(28 * lockScreenUi.s)
                height: width
                sourceSize.width: width * 2
                sourceSize.height: height * 2
                source: xpShut.status === Image.Ready ? Qt.resolvedUrl(offArea.containsMouse ? "images/xp/shtdbtna.png" : "images/xp/shtdbtn.png")
                                                      : Qt.resolvedUrl("images/turnoff.svg")
                anchors.verticalCenter: parent.verticalCenter
                Image {
                    id: xpShut
                    visible: false
                    source: Qt.resolvedUrl("images/xp/shtdbtn.png")
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Str.t("turnOffComputer")
                color: "#ffffff"
                font.family: "Tahoma"
                font.pixelSize: Math.round(18 * lockScreenUi.s)
                font.underline: offArea.containsMouse
            }
        }
        MouseArea {
            id: offArea
            anchors.fill: offRow
            visible: offRow.visible
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: powerDialog.visible = true
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: Math.round(26 * lockScreenUi.s)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(parent.height * 0.125 / 2 - height / 2)
            horizontalAlignment: Text.AlignRight
            text: Str.t("afterLogon")
            color: "#ffffff"
            font.family: "Tahoma"
            font.pixelSize: Math.round(11 * lockScreenUi.s)
        }

        // okno "Wyłączanie komputera" dostępne z zablokowanego ekranu
        Item {
            id: powerDialog
            anchors.fill: parent
            visible: false
            Rectangle {
                anchors.fill: parent
                color: "#000000"
                opacity: 0.45
            }
            MouseArea {
                anchors.fill: parent
                onClicked: powerDialog.visible = false
            }
            XpDialogBox {
                anchors.centerIn: parent
                s: lockScreenUi.s * 1.15
                title: Str.t("turnOffTitle")
                cancelText: Str.t("cancel")
                onCancel: powerDialog.visible = false
                XpDialogButton {
                    visible: sessionManagement.canSuspend
                    s: lockScreenUi.s * 1.15
                    icon: Qt.resolvedUrl("images/standby.svg")
                    iconBase: Qt.resolvedUrl("images/xp/gina_standby_button")
                    text: Str.t("standBy")
                    onClicked: {
                        powerDialog.visible = false;
                        sessionManagement.suspend();
                    }
                }
                XpDialogButton {
                    visible: sessionManagement.canHibernate
                    s: lockScreenUi.s * 1.15
                    icon: Qt.resolvedUrl("images/standby.svg")
                    iconBase: Qt.resolvedUrl("images/xp/gina_standby_button")
                    text: Str.t("hibernate")
                    onClicked: {
                        powerDialog.visible = false;
                        sessionManagement.hibernate();
                    }
                }
                XpDialogButton {
                    visible: sessionManagement.canSwitchUser
                    s: lockScreenUi.s * 1.15
                    icon: Qt.resolvedUrl("images/switchuser.svg")
                    iconBase: Qt.resolvedUrl("images/xp/gina_switch_user_button")
                    text: Str.t("switchUser")
                    onClicked: {
                        powerDialog.visible = false;
                        sessionManagement.switchUser();
                    }
                }
            }
        }

        // komunikaty ekranowe (głośność, jasność) - standardowy element Plasmy
        Loader {
            z: 2
            active: root.viewVisible
            source: StandardPaths.locate(StandardPaths.GenericDataLocation,
                "plasma/shells/org.kde.plasma.desktop/contents/lockscreen/LockOsd.qml")
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(parent.height * 0.15)
        }
    }

    Component.onCompleted: {
        // XP pokazuje ekran powitalny od razu
        lockScreenRoot.uiVisible = true;
    }
}
