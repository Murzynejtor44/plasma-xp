/*
    Plasma XP - ekran logowania SDDM: ekran powitalny Windows XP.
    Układ, rozmiary, kolory i zachowanie według LogonUI z xfce-winxp-tc
    (base/logonui/src/res/welcome.ui, welcphs1-3.ui, useritem.ui, balloon.ui, welcome-ui.css,
    welcome/ui.c, userlist.c, balloon.c). Wszystkie wymiary w pikselach ekranu 1024x768,
    mnożone przez root.s.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Shapes

import "strings.js" as Str

Rectangle {
    id: root

    width: 1024
    height: 768
    color: "#5a7edc"

    // skala: "scale" w theme.conf albo ekran XP 1024x768 rozciągnięty na bieżący
    readonly property real s: Number(config.scale) > 0 ? Number(config.scale)
                                                        : Math.max(1, Math.min(width / 1024, height / 768))
    function u(v) { return Math.round(v * s); }
    function pt(p) { return Math.round(p * 96 / 72 * s); }   // pt z CSS przy 96 dpi

    readonly property bool animatedLogo: String(config.animatedLogo) === "true"
    readonly property bool waitScreen: String(config.waitScreen) !== "false"

    // stan jak WinTCGinaState: "wait" (Proszę czekać), "prompt" (lista kont), "welcome" (witaj)
    property string phase: waitScreen ? "wait" : "prompt"
    property int selectedUser: -1
    property bool listHovered: false
    property bool attemptActive: false
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0

    // dymek: "" (brak), "error" (złe hasło), "warning" (Caps Lock)
    property string balloonType: ""
    property real balloonX: 0
    property real balloonY: 0

    readonly property Item selectedTile: selectedUser >= 0 ? userRepeater.itemAt(selectedUser) : null

    function selectUser(i) {
        if (attemptActive || i === selectedUser) {
            return;
        }
        hideBalloon();
        if (selectedTile) {
            selectedTile.clearPassword();
        }
        selectedUser = i;
        if (selectedTile) {
            selectedTile.focusPassword();
            if (keyboard.capsLock) {
                showBalloon("warning");
            }
        }
    }
    function unselectAll() {
        if (attemptActive) {
            return;
        }
        hideBalloon();
        if (selectedTile) {
            selectedTile.clearPassword();
        }
        selectedUser = -1;
        root.forceActiveFocus();
    }
    function navigate(step) {
        if (attemptActive || userRepeater.count === 0) {
            return;
        }
        if (selectedUser < 0) {
            selectUser(0);
        } else {
            selectUser(Math.max(0, Math.min(userRepeater.count - 1, selectedUser + step)));
        }
    }
    function tryLogon(name, password) {
        if (attemptActive) {
            return;
        }
        hideBalloon();
        attemptActive = true;
        sddm.login(name, password, sessionIndex);
        if (selectedTile) {
            selectedTile.clearPassword();
        }
    }
    function showBalloon(type) {
        if (!selectedTile) {
            return;
        }
        // userlist.c: margines x + 70, y + 60 od obrazu konta
        var p = selectedTile.mapToItem(root, selectedTile.pictureX + u(70), selectedTile.pictureY + u(60));
        balloonX = p.x;
        balloonY = p.y;
        balloonType = type;
        balloon.opacity = 0;
        balloonFadeIn.restart();
        balloonTimer.restart();
    }
    function hideBalloon() {
        balloonType = "";
        balloonTimer.stop();
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.attemptActive = false;
            if (root.selectedTile) {
                root.selectedTile.focusPassword();
            }
            root.showBalloon("error");
        }
        function onLoginSucceeded() {
            root.hideBalloon();
            root.phase = "welcome";
        }
    }
    Connections {
        target: keyboard
        function onCapsLockChanged() {
            if (!root.selectedTile || !root.selectedTile.passwordFocused || root.attemptActive) {
                return;
            }
            if (keyboard.capsLock) {
                root.showBalloon("warning");
            } else if (root.balloonType === "warning") {
                root.hideBalloon();
            }
        }
    }

    Timer {
        // ui.c: DELAY_SECONDS_AT_LEAST
        running: root.phase === "wait"
        interval: 2000
        onTriggered: root.phase = "prompt"
    }
    Timer {
        id: balloonTimer
        interval: 6000
        onTriggered: root.hideBalloon()
    }

    focus: true
    Keys.onUpPressed: root.navigate(-1)
    Keys.onDownPressed: root.navigate(1)

    // ------------------------------------------------------------- pasy (welcome.ui)
    Rectangle {
        id: header
        width: parent.width
        height: root.u(71)
        color: "#00309c"
    }
    Item {
        id: headerSep
        y: header.height
        width: parent.width
        height: Math.max(2, root.u(2))
        Image {
            id: hsepa
            anchors.fill: parent
            source: "images/xp/hsepa.png"
            fillMode: Image.Stretch
        }
        Rectangle {
            anchors.fill: parent
            visible: hsepa.status !== Image.Ready
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#5b7edc" }
                GradientStop { position: 0.2; color: "#c3d9fd" }
                GradientStop { position: 0.55; color: "#adc6f6" }
                GradientStop { position: 0.9; color: "#5a7edc" }
            }
        }
    }

    Rectangle {
        id: footer
        anchors.bottom: parent.bottom
        width: parent.width
        height: root.u(93)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#3733ac" }
            GradientStop { position: 0.15; color: "#3733ac" }
            GradientStop { position: 1.0; color: "#00309c" }
        }
    }
    Item {
        id: footerSep
        anchors.bottom: footer.top
        width: parent.width
        height: hsepb.status === Image.Ready ? Math.max(3, root.u(3)) : Math.max(2, root.u(2))
        Image {
            id: hsepb
            anchors.fill: parent
            source: "images/xp/hsepb.png"
            fillMode: Image.Stretch
        }
        Rectangle {
            anchors.fill: parent
            visible: hsepb.status !== Image.Ready
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#5076d4" }
                GradientStop { position: 0.2; color: "#f99736" }
                GradientStop { position: 0.6; color: "#c2814d" }
                GradientStop { position: 1.0; color: "#00309c" }
            }
        }
    }

    // ------------------------------------------------------------- środek
    Item {
        id: content
        y: headerSep.y + headerSep.height
        width: parent.width
        height: footerSep.y - y
        clip: true

        // poświata w lewym górnym rogu (logonui.exe)
        Image {
            width: root.u(219)
            height: root.u(207)
            source: "images/xp/bglight.png"
            fillMode: Image.Stretch
        }

        // klik poza listą kont: odznacz (userlist.c: on_outside_click)
        MouseArea {
            anchors.fill: parent
            enabled: root.phase === "prompt"
            onPressed: root.unselectAll()
        }

        // ---- welcphs1.ui: "Proszę czekać..."
        Column {
            visible: root.phase === "wait"
            anchors.centerIn: parent
            width: root.u(400)
            Image {
                anchors.right: parent.right
                width: root.u(137)
                height: root.u(86)
                source: "images/xp/logo.png"
            }
            Text {
                anchors.right: parent.right
                anchors.rightMargin: root.u(24)
                topPadding: root.u(13)
                text: Str.t("pleaseWait")
                color: "#ffffff"
                font.family: "Tahoma"
                font.pixelSize: root.pt(14)
            }
        }

        // ---- welcphs3.ui: "witaj"
        Item {
            visible: root.phase === "welcome"
            anchors.centerIn: parent
            width: root.u(400)
            height: welcomeText.implicitHeight
            Text {
                x: welcomeText.x + root.u(2)
                y: root.u(3)
                text: welcomeText.text
                font: welcomeText.font
                color: "#3151b5"
            }
            Text {
                id: welcomeText
                anchors.right: parent.right
                text: Str.t("welcome")
                color: "#ffffff"
                font.family: "Arial"
                font.pixelSize: root.u(50)
                font.italic: true
                font.bold: true
            }
        }

        // ---- welcphs2.ui: logo i instrukcja | separator | lista kont
        Item {
            id: login
            anchors.fill: parent
            visible: root.phase === "prompt"

            Image {
                id: vsep
                x: Math.round(parent.width / 2)
                width: Math.max(1, Math.round(root.s))
                height: parent.height
                source: "images/xp/vsep.png"
                fillMode: Image.Stretch
            }
            Rectangle {
                visible: vsep.status !== Image.Ready
                anchors.fill: vsep
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#5b7edc" }
                    GradientStop { position: 0.5; color: "#91aeee" }
                    GradientStop { position: 1.0; color: "#5a7edc" }
                }
            }

            Image {
                id: logo
                visible: !root.animatedLogo
                anchors.right: vsep.left
                anchors.rightMargin: root.u(16)
                anchors.bottom: parent.verticalCenter
                width: root.u(137)
                height: root.u(86)
                source: "images/xp/logo.png"
            }
            AnimatedSprite {
                visible: root.animatedLogo
                running: visible
                anchors.fill: logo
                source: "images/xp/logoani.png"
                frameWidth: 137
                frameHeight: 86
                frameCount: 50
                frameRate: 15
                interpolate: false
            }
            Text {
                id: instruction
                anchors.right: vsep.left
                anchors.rightMargin: root.u(16 + 24)
                anchors.top: parent.verticalCenter
                anchors.topMargin: root.u(13)
                text: Str.t("toBegin")
                color: "#ffffff"
                font.family: "Tahoma"
                font.pixelSize: root.pt(14)
            }

            Flickable {
                id: userFlick
                x: vsep.x + vsep.width + root.u(16)
                width: root.u(348)
                height: parent.height
                contentWidth: width
                contentHeight: Math.max(height, userColumn.height)
                interactive: userColumn.height > height
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                HoverHandler {
                    onHoveredChanged: root.listHovered = hovered
                }
                // puste miejsce nad i pod kontami: odznacz
                MouseArea {
                    width: userFlick.contentWidth
                    height: userFlick.contentHeight
                    onPressed: root.unselectAll()
                }

                Column {
                    id: userColumn
                    y: Math.max(0, (userFlick.height - height) / 2)
                    width: userFlick.width

                    Repeater {
                        id: userRepeater
                        model: userModel
                        delegate: Item {
                            id: tile
                            required property int index
                            required property string name
                            required property string realName
                            required property string icon

                            readonly property bool selected: root.selectedUser === index
                            readonly property bool hovered: tileHover.hovered && !root.attemptActive
                            readonly property bool hot: selected || hovered
                            readonly property bool faded: !hot && (root.selectedUser >= 0 || root.listHovered)
                            readonly property real pictureX: picture.x
                            readonly property real pictureY: picture.y
                            readonly property bool passwordFocused: password.activeFocus

                            function clearPassword() { password.text = ""; }
                            function focusPassword() { password.forceActiveFocus(); }

                            width: root.u(348)
                            height: root.u(96)

                            HoverHandler {
                                id: tileHover
                                cursorShape: tile.selected ? Qt.ArrowCursor : Qt.PointingHandCursor
                            }
                            MouseArea {
                                anchors.fill: parent
                                onPressed: root.selectUser(tile.index)
                            }

                            // useritem.ui: tło zaznaczenia usersel.png 348x72 (12 px od góry)
                            Image {
                                y: root.u(12)
                                width: root.u(348)
                                height: root.u(72)
                                visible: tile.selected
                                source: "images/xp/usersel.png"
                                fillMode: Image.Stretch
                            }

                            Item {
                                anchors.fill: parent
                                opacity: tile.faded ? 0.4 : 1
                                Behavior on opacity {
                                    NumberAnimation { duration: tile.faded ? 300 : 150; easing.type: Easing.InOutQuad }
                                }

                                // ramka 58x58 (tile.png / tilehot.png) i obraz konta 48x48
                                Image {
                                    x: root.u(7)
                                    y: root.u(19)
                                    width: root.u(58)
                                    height: root.u(58)
                                    source: tile.hot ? "images/xp/tilehot.png" : "images/xp/tile.png"
                                }
                                Image {
                                    id: picture
                                    x: root.u(12)
                                    y: root.u(24)
                                    width: root.u(48)
                                    height: root.u(48)
                                    sourceSize.width: 96
                                    sourceSize.height: 96
                                    fillMode: Image.PreserveAspectCrop
                                    smooth: true
                                    source: tile.icon !== "" && tile.icon.indexOf("/sddm/faces/") < 0 ? tile.icon : "images/xp/userpic.png"
                                    onStatusChanged: if (status === Image.Error) source = "images/xp/userpic.png"
                                }
                                Text {
                                    id: nameLabel
                                    // useritem.ui ma 9 px marginesu nad nazwą, ale wtedy pole hasła
                                    // wystaje pod tło 72 px; jak w XP: tekst od góry ramki, pole nad dołem tła
                                    x: root.u(72 + 5)
                                    y: root.u(15)
                                    width: tile.width - x - root.u(5)
                                    elide: Text.ElideRight
                                    text: tile.realName !== "" ? tile.realName : tile.name
                                    color: "#ffffff"
                                    font.family: "Tahoma"
                                    font.pixelSize: root.pt(14)
                                }
                            }

                            Text {
                                id: typePassword
                                visible: tile.selected
                                x: root.u(72 + 4)
                                y: root.u(39)
                                text: Str.t("typePassword")
                                color: "#ffffff"
                                font.family: "Tahoma"
                                font.pixelSize: root.pt(9)
                            }

                            // pole hasła: entry.png 171x26
                            Item {
                                id: entry
                                visible: tile.selected
                                x: root.u(72)
                                y: root.u(55)
                                width: root.u(171)
                                height: root.u(26)
                                opacity: root.attemptActive ? 0.6 : 1
                                Image {
                                    id: entryImage
                                    anchors.fill: parent
                                    source: "images/xp/entry.png"
                                    fillMode: Image.Stretch
                                }
                                Rectangle {
                                    visible: entryImage.status !== Image.Ready
                                    anchors.fill: parent
                                    radius: root.u(5)
                                    color: "#ffffff"
                                }
                                TextInput {
                                    id: password
                                    anchors.fill: parent
                                    anchors.leftMargin: root.u(2 + 3)
                                    anchors.rightMargin: root.u(5 + 2)
                                    anchors.topMargin: root.u(2)
                                    anchors.bottomMargin: root.u(5)
                                    verticalAlignment: TextInput.AlignVCenter
                                    clip: true
                                    enabled: tile.selected && !root.attemptActive
                                    echoMode: TextInput.Password
                                    passwordCharacter: "●"
                                    passwordMaskDelay: 0
                                    color: "#000000"
                                    selectionColor: "#316ac5"
                                    font.family: "Tahoma"
                                    font.pixelSize: root.pt(14)
                                    onAccepted: root.tryLogon(tile.name, text)
                                    Keys.onUpPressed: root.navigate(-1)
                                    Keys.onDownPressed: root.navigate(1)
                                    Keys.onPressed: function(event) {
                                        // userlist.c: każdy klawisz poza Enter/strzałkami/Caps Lock chowa dymek
                                        if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter
                                                && event.key !== Qt.Key_CapsLock) {
                                            root.hideBalloon();
                                        }
                                    }
                                    onActiveFocusChanged: {
                                        if (activeFocus && keyboard.capsLock && !root.attemptActive) {
                                            root.showBalloon("warning");
                                        }
                                    }
                                }
                            }

                            // zielona strzałka gobtn.png 26x26
                            Image {
                                visible: tile.selected
                                x: entry.x + entry.width + root.u(4)
                                y: entry.y + root.u(2)
                                width: root.u(26)
                                height: root.u(26)
                                opacity: root.attemptActive ? 0.6 : 1
                                source: goArea.containsMouse ? "images/xp/gobtna.png" : "images/xp/gobtn.png"
                                MouseArea {
                                    id: goArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: !root.attemptActive
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.tryLogon(tile.name, password.text)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------------------- stopka
    Item {
        anchors.fill: footer
        visible: root.phase === "prompt"

        Row {
            id: shutdownButton
            x: root.u(16)
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.u(8)
            Image {
                anchors.verticalCenter: parent.verticalCenter
                width: root.u(26)
                height: root.u(26)
                source: shutdownArea.containsMouse ? "images/xp/shtdbtna.png" : "images/xp/shtdbtn.png"
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Str.t("turnOffComputer")
                color: "#ffffff"
                font.family: "Tahoma"
                font.pixelSize: root.pt(14)
            }
        }
        MouseArea {
            id: shutdownArea
            anchors.fill: shutdownButton
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.hideBalloon();
                powerDialog.visible = true;
            }
        }

        Text {
            id: accountsHint
            anchors.right: parent.right
            anchors.rightMargin: root.u(16)
            anchors.verticalCenter: parent.verticalCenter
            text: Str.t("afterLogon")
            color: "#ffffff"
            font.family: "Tahoma"
            font.pixelSize: root.pt(10)
        }
    }

    // ------------------------------------------------------------- dymek (balloon.ui)
    Item {
        id: balloon
        visible: root.balloonType !== "" && root.phase === "prompt"
        x: root.balloonX
        y: root.balloonY
        width: balloonBox.width
        height: balloonBox.y + balloonBox.height
        opacity: 0
        NumberAnimation on opacity {
            id: balloonFadeIn
            running: false
            from: 0
            to: 1
            duration: 300
            easing.type: Easing.InOutQuad
        }

        Rectangle {
            id: balloonBox
            y: root.u(19)
            width: balloonColumn.width + 2 * root.u(8) + 2
            height: balloonColumn.height + 2 * root.u(8) + 2
            radius: root.u(8)
            color: "#ffffe1"
            border.color: "#000000"
            border.width: 1

            Column {
                id: balloonColumn
                x: root.u(8) + 1
                y: root.u(8) + 1
                Row {
                    spacing: root.u(6)
                    Image {
                        width: root.u(20)
                        height: root.u(20)
                        source: root.balloonType === "warning" ? "images/xp/exclamation.png" : "images/xp/error.png"
                    }
                    Text {
                        text: root.balloonType === "warning" ? Str.t("capsLock") : Str.t("forgotTitle")
                        color: "#000000"
                        font.family: "Tahoma"
                        font.pixelSize: root.pt(10)
                        font.bold: true
                    }
                }
                Text {
                    id: balloonMessage
                    topPadding: root.u(5)
                    // max-width-chars 50
                    width: Math.min(implicitWidth, root.u(300))
                    wrapMode: Text.WordWrap
                    text: root.balloonType === "warning" ? Str.t("capsLockText") : Str.t("forgotText")
                    color: "#000000"
                    font.family: "Tahoma"
                    font.pixelSize: root.pt(8)
                }
            }
        }
        // strzałka z balloon.c: trójkąt 12x20 przy lewej krawędzi, x od 10
        Shape {
            width: root.u(22)
            height: root.u(20) + 1
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1
                fillColor: "#ffffe1"
                startX: root.u(10); startY: 0
                PathLine { x: root.u(22); y: root.u(20) + 1 }
                PathLine { x: root.u(10); y: root.u(20) + 1 }
                PathLine { x: root.u(10); y: 0 }
            }
            ShapePath {
                strokeWidth: 1
                strokeColor: "#000000"
                fillColor: "transparent"
                startX: root.u(22); startY: root.u(20)
                PathLine { x: root.u(10); y: 0 }
                PathLine { x: root.u(10); y: root.u(20) }
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.hideBalloon()
        }
    }

    // ------------------------------------------------------------- "Wyłącz komputer"
    Item {
        id: powerDialog
        anchors.fill: parent
        visible: false
        onVisibleChanged: if (visible) forceActiveFocus(); else root.forceActiveFocus()
        Keys.onEscapePressed: visible = false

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
            s: root.s
            title: Str.t("turnOffTitle")
            cancelText: Str.t("cancel")
            onCancel: powerDialog.visible = false
            XpDialogButton {
                visible: sddm.canSuspend
                s: root.s
                icon: "images/standby.svg"
                iconBase: "images/xp/gina_standby_button"
                text: Str.t("standBy")
                onClicked: sddm.suspend()
            }
            XpDialogButton {
                visible: sddm.canPowerOff
                s: root.s
                icon: "images/turnoff.svg"
                iconBase: "images/xp/gina_shutdown_button"
                text: Str.t("shutDown")
                onClicked: sddm.powerOff()
            }
            XpDialogButton {
                visible: sddm.canReboot
                s: root.s
                icon: "images/restart.svg"
                iconBase: "images/xp/gina_restart_button"
                text: Str.t("restart")
                onClicked: sddm.reboot()
            }
        }
    }

    Component.onCompleted: {
        root.forceActiveFocus();
        // jedno konto: od razu pole hasła (jak XP z jednym kontem)
        if (userRepeater.count === 1) {
            root.selectedUser = 0;
        }
    }
    onPhaseChanged: {
        if (phase === "prompt" && selectedTile) {
            selectedTile.focusPassword();
        }
    }
}
