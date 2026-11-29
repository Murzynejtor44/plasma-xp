/*
    Okno "Uruchamianie" (Start > Uruchom...)
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Dialogs

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.plasmoid

import "../code/strings.js" as Str

Window {
    id: win

    title: Str.t("runTitle")
    width: 347
    height: 156
    minimumWidth: width
    maximumWidth: width
    minimumHeight: height
    maximumHeight: height
    flags: Qt.Dialog
    color: "#ece9d8"

    function openDialog() {
        input.editText = "";
        show();
        raise();
        requestActivate();
        input.forceActiveFocus();
    }

    function accept() {
        const cmd = input.editText.trim();
        if (cmd === "") {
            return;
        }
        let hist = Array.from(Plasmoid.configuration.runHistory).filter(h => h !== cmd);
        hist.unshift(cmd);
        Plasmoid.configuration.runHistory = hist.slice(0, 15);
        kicker.run(cmd);
        win.close();
    }

    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Window

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: win.close()

        Kirigami.Icon {
            x: 12; y: 12
            width: 32; height: 32
            source: "system-run"
        }
        Text {
            x: 56; y: 12
            width: parent.width - 68
            text: Str.t("runText")
            wrapMode: Text.WordWrap
            font.family: "Tahoma"
            font.pixelSize: 11
            color: "#000000"
        }
        Text {
            x: 12
            anchors.verticalCenter: input.verticalCenter
            text: Str.t("open")
            font.family: "Tahoma"
            font.pixelSize: 11
            color: "#000000"
        }
        PlasmaComponents3.ComboBox {
            id: input
            x: 56; y: 62
            width: parent.width - 68
            height: 22
            editable: true
            model: Plasmoid.configuration.runHistory
            font.family: "Tahoma"
            font.pixelSize: 11
            onAccepted: win.accept()
            Keys.onReturnPressed: win.accept()
            Keys.onEnterPressed: win.accept()
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            spacing: 6
            PlasmaComponents3.Button {
                width: 75; height: 23
                text: Str.t("ok")
                font.family: "Tahoma"; font.pixelSize: 11
                enabled: input.editText.trim() !== ""
                onClicked: win.accept()
            }
            PlasmaComponents3.Button {
                width: 75; height: 23
                text: Str.t("cancel")
                font.family: "Tahoma"; font.pixelSize: 11
                onClicked: win.close()
            }
            PlasmaComponents3.Button {
                width: 75; height: 23
                text: Str.t("browse")
                font.family: "Tahoma"; font.pixelSize: 11
                onClicked: fileDialog.open()
            }
        }
    }

    FileDialog {
        id: fileDialog
        title: Str.t("browse")
        onAccepted: input.editText = selectedFile.toString().replace(/^file:\/\//, "")
    }
}
