/*
    Menu Start w stylu Windows XP
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.private.sessions as Sessions
import org.kde.coreaddons as KCoreAddons

import "../code/strings.js" as Str

PlasmaCore.Dialog {
    id: dialog

    type: PlasmaCore.Dialog.AppletPopup
    flags: Qt.WindowStaysOnTopHint
    location: Plasmoid.location
    hideOnWindowDeactivate: true
    backgroundHints: PlasmaCore.Dialog.NoBackground
    visualParent: startButton

    property Kicker.SubMenu allProgramsDialog: null
    property Kicker.SubMenu recentDialog: null

    function closeSubMenus() {
        if (allProgramsDialog) {
            allProgramsDialog.delayedDestroy();
            allProgramsDialog = null;
        }
        if (recentDialog) {
            recentDialog.delayedDestroy();
            recentDialog = null;
        }
    }

    function openSubMenu(which, anchorItem, model) {
        if (which === "all" && allProgramsDialog) {
            return;
        }
        if (which === "recent" && recentDialog) {
            return;
        }
        closeSubMenus();
        const d = kicker.itemListDialogComponent.createObject(anchorItem, {
            visualParent: anchorItem,
            model: model,
            visible: Qt.binding(() => dialog.visible),
            dialogMirrored: false
        });
        d.interactionConcluded.connect(kicker.closeMenu);
        d.mainItem.forceActiveFocus(Qt.TabFocusReason);
        if (which === "all") {
            allProgramsDialog = d;
        } else {
            recentDialog = d;
        }
    }

    onVisibleChanged: {
        searchField.text = "";
        keyItem = null;
        if (!visible) {
            closeSubMenus();
        } else {
            frequentApps.refresh();
            dialog.updateMfu();
            kicker.refreshTaskbarPins();
            searchField.forceActiveFocus();
        }
    }

    // nawigacja strzałkami jak w XP: góra/dół w kolumnie, lewo/prawo między kolumnami
    property Item keyItem: null
    function columnItems(column) {
        const items = [];
        for (let i = 0; i < column.children.length; ++i) {
            const c = column.children[i];
            if (c instanceof XpMenuItem && c.visible) {
                items.push(c);
            }
        }
        if (column === leftColumn) {
            items.push(allPrograms);
        }
        return items;
    }
    function moveKey(dy, dx) {
        const left = columnItems(leftColumn);
        const right = columnItems(rightColumn);
        let column = right.includes(keyItem) ? right : left;
        if (dx !== 0 && keyItem) {
            column = dx > 0 ? right : left;
            keyItem = column[Math.min(column.length - 1, 0)];
            return;
        }
        const i = column.indexOf(keyItem);
        keyItem = i < 0 ? column[dy > 0 ? 0 : column.length - 1] : column[(i + dy + column.length) % column.length];
    }
    function activateKeyItem() {
        if (keyItem) {
            keyItem.triggered();
        }
    }

    // wyszukiwanie: wystarczy zacząć pisać po otwarciu menu (klawiszem Win albo przyciskiem)
    readonly property bool searching: searchField.text !== ""
    function triggerSearchResult(index) {
        const matches = resultsList.model;
        if (!matches || index < 0 || index >= resultsList.count) {
            return;
        }
        matches.trigger(index, "", null);
        kicker.closeMenu();
    }

    readonly property KCoreAddons.KUser kuser: KCoreAddons.KUser {}

    readonly property Kicker.SimpleFavoritesModel pinnedApps: kicker.pinnedFavorites

    // wiersze listy "najczęściej używane" do pokazania: bez przypiętych i bez duplikatów
    property var mfuRows: []
    readonly property var mfuSource: frequentApps.count >= 3 ? frequentApps : defaultApps
    function updateMfu() {
        const pinned = [];
        for (let i = 0; i < pinnedApps.count; ++i) {
            pinned.push(pinnedApps.data(pinnedApps.index(i, 0), Qt.DisplayRole));
        }
        const src = mfuSource;
        const rows = [];
        const seen = [];
        for (let i = 0; i < src.count && rows.length < Plasmoid.configuration.frequentCount; ++i) {
            const name = src.data(src.index(i, 0), Qt.DisplayRole);
            if (pinned.includes(name) || seen.includes(name)) {
                continue;
            }
            seen.push(name);
            rows.push(i);
        }
        mfuRows = rows;
    }
    readonly property Connections mfuWatcher: Connections {
        target: frequentApps
        function onCountChanged() { dialog.updateMfu(); }
    }

    readonly property Kicker.SimpleFavoritesModel defaultApps: Kicker.SimpleFavoritesModel {
        favorites: ["org.kde.dolphin.desktop", "org.kde.konsole.desktop", "org.kde.kate.desktop",
                    "org.kde.kwrite.desktop", "org.kde.kcalc.desktop", "org.kde.gwenview.desktop", "vlc.desktop"]
    }

    mainItem: FocusScope {
        id: menu

        readonly property int shadow: 4
        readonly property int menuWidth: 380
        width: menuWidth + shadow
        height: frame.height + shadow

        Keys.onEscapePressed: {
            if (dialog.allProgramsDialog || dialog.recentDialog) {
                dialog.closeSubMenus();
            } else {
                kicker.closeMenu();
            }
        }

        // oryginalne grafiki menu Start (instaluje xp-assets)
        readonly property url xpRes: Qt.resolvedUrl("../images/xp/")
        readonly property bool xp: xpProbe.status === Image.Ready
        Image {
            id: xpProbe
            visible: false
            source: menu.xpRes + "start_userpane_body.png"
        }

        // cień pod menu (jak w XP: z prawej i u dołu)
        Rectangle {
            x: menu.shadow; y: menu.shadow
            width: frame.width; height: frame.height
            radius: 7
            color: "#000000"
            opacity: 0.28
        }

        Rectangle {
            id: frame
            width: menu.menuWidth
            height: header.height + body.height + footer.height + 2
            topLeftRadius: 7
            topRightRadius: 7
            antialiasing: true
            color: Str.c("frame")
            border.color: Str.c("frameBorder")
            border.width: 1

            // kliknięcie w puste miejsce menu zamyka otwarte podmenu
            MouseArea {
                anchors.fill: parent
                z: -1
                onPressed: dialog.closeSubMenus()
            }

            // ---------------- nagłówek
            Rectangle {
                id: header
                x: 1; y: 1
                width: parent.width - 2
                height: menu.xp ? 63 : 58
                topLeftRadius: 6
                topRightRadius: 6
                antialiasing: true
                color: "transparent"
                gradient: menu.xp ? null : headerGradient
                Image {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    anchors.topMargin: 5
                    visible: menu.xp
                    source: menu.xpRes + "start_userpane_body.png"
                    fillMode: Image.Stretch
                }
                BorderImage {
                    anchors.fill: parent
                    visible: menu.xp
                    source: menu.xpRes + "start_userpane_border.png"
                    border { left: 6; top: 5; right: 6; bottom: 0 }
                }
                Gradient {
                    id: headerGradient
                    GradientStop { position: 0.00; color: "#1868ce" }
                    GradientStop { position: 0.12; color: "#0e60cb" }
                    GradientStop { position: 0.20; color: "#0e60cb" }
                    GradientStop { position: 0.32; color: "#1164cf" }
                    GradientStop { position: 0.47; color: "#1b6cd3" }
                    GradientStop { position: 0.60; color: "#2476dc" }
                    GradientStop { position: 0.77; color: "#3482e3" }
                    GradientStop { position: 0.90; color: "#428ee9" }
                    GradientStop { position: 1.00; color: "#4791eb" }
                }
                Rectangle {
                    // jasna linia u góry nagłówka
                    visible: !menu.xp
                    x: 6; y: 1; width: parent.width - 12; height: 1
                    color: "#ffffff"; opacity: 0.25
                }

                Rectangle {
                    id: userPictureFrame
                    x: 7; anchors.verticalCenter: parent.verticalCenter
                    width: 48; height: 48
                    radius: 3
                    color: "#ffffff"
                    border.color: "#d6e4f8"
                    Image {
                        anchors.fill: parent
                        anchors.margins: 2
                        source: dialog.kuser.faceIconUrl.toString() !== "" ? dialog.kuser.faceIconUrl
                              : (menu.xp ? menu.xpRes + "userpic.png" : Qt.resolvedUrl("../images/user.svg"))
                        sourceSize.width: 96
                        sourceSize.height: 96
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                    }
                }
                Text {
                    x: userName.x + 1; y: userName.y + 1
                    text: userName.text; font: userName.font
                    color: Str.c("userShadow"); opacity: 0.8
                }
                Text {
                    id: userName
                    anchors.left: userPictureFrame.right
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: dialog.kuser.fullName !== "" ? dialog.kuser.fullName : dialog.kuser.loginName
                    color: "#ffffff"
                    font.family: "Trebuchet MS"
                    font.bold: true
                    font.pixelSize: 15
                }
            }
            // pomarańczowa linia pod nagłówkiem
            Rectangle {
                visible: !menu.xp
                x: 1; y: header.y + header.height - 2
                width: header.width; height: 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#00da884a" }
                    GradientStop { position: 0.5; color: "#da884a" }
                    GradientStop { position: 1.0; color: "#00da884a" }
                }
            }

            // ---------------- treść: dwie kolumny
            Item {
                id: body
                x: 2
                y: header.y + header.height
                width: parent.width - 4
                height: Math.max(leftColumn.implicitHeight + 44, rightColumn.implicitHeight) + 12

                Rectangle {
                    id: leftPane
                    width: 190
                    height: parent.height
                    color: Str.c("left")
                    BorderImage {
                        anchors.fill: parent
                        visible: menu.xp
                        source: menu.xpRes + "start_programs_border.png"
                        border { left: 2; top: 3; right: 0; bottom: 1 }
                    }

                    // pole wyszukiwania - niewidoczne, dopóki nic nie wpiszesz
                    Rectangle {
                        id: searchBox
                        x: 6; y: 6
                        width: parent.width - 12
                        height: 21
                        opacity: dialog.searching ? 1 : 0
                        color: "#ffffff"
                        border.color: "#7f9db9"
                        border.width: 1
                        TextInput {
                            id: searchField
                            anchors.fill: parent
                            anchors.leftMargin: 4
                            anchors.rightMargin: 4
                            verticalAlignment: TextInput.AlignVCenter
                            clip: true
                            color: "#000000"
                            selectionColor: "#316ac5"
                            selectedTextColor: "#ffffff"
                            font.family: "Tahoma"
                            font.pixelSize: 11
                            onTextChanged: {
                                dialog.keyItem = null;
                                runnerModel.query = text;
                                resultsList.currentIndex = 0;
                                if (text !== "") {
                                    dialog.closeSubMenus();
                                }
                            }
                            Keys.onEscapePressed: event => {
                                if (text !== "") {
                                    text = "";
                                } else if (dialog.allProgramsDialog || dialog.recentDialog) {
                                    dialog.closeSubMenus();
                                } else {
                                    kicker.closeMenu();
                                }
                            }
                            Keys.onUpPressed: dialog.searching ? resultsList.decrementCurrentIndex() : dialog.moveKey(-1, 0)
                            Keys.onDownPressed: dialog.searching ? resultsList.incrementCurrentIndex() : dialog.moveKey(1, 0)
                            Keys.onLeftPressed: event => {
                                if (dialog.searching) {
                                    event.accepted = false;
                                } else {
                                    dialog.moveKey(0, -1);
                                }
                            }
                            Keys.onRightPressed: event => {
                                if (dialog.searching) {
                                    event.accepted = false;
                                } else if (dialog.keyItem === allPrograms || dialog.keyItem === recentItem) {
                                    dialog.activateKeyItem();
                                } else {
                                    dialog.moveKey(0, 1);
                                }
                            }
                            Keys.onReturnPressed: dialog.searching ? dialog.triggerSearchResult(Math.max(0, resultsList.currentIndex)) : dialog.activateKeyItem()
                            Keys.onEnterPressed: dialog.searching ? dialog.triggerSearchResult(Math.max(0, resultsList.currentIndex)) : dialog.activateKeyItem()
                        }
                    }

                    ListView {
                        id: resultsList
                        visible: dialog.searching
                        x: 0
                        y: searchBox.y + searchBox.height + 4
                        width: parent.width
                        height: allPrograms.y - y - 8
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        highlightMoveDuration: 0
                        model: dialog.searching && runnerModel.count > 0 ? runnerModel.modelForRow(0) : null
                        delegate: XpMenuItem {
                            required property int index
                            required property var model
                            width: resultsList.width
                            iconSource: model.decoration
                            iconSize: 24
                            title: model.display
                            subtitle: model.description ?? ""
                            highlighted: ListView.isCurrentItem
                            itemModel: model
                            favoriteId: model.favoriteId ?? ""
                            favoritesModel: dialog.pinnedApps
                            sourceModel: resultsList.model
                            sourceIndex: index
                            onTriggered: dialog.triggerSearchResult(index)
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 8
                            visible: resultsList.count === 0
                            text: runnerModel.querying ? Str.t("searching") : Str.t("noResults")
                            color: "#7f7f7f"
                            font.family: "Tahoma"
                            font.pixelSize: 11
                        }
                    }

                    ColumnLayout {
                        id: leftColumn
                        x: 0; y: 6
                        width: parent.width
                        visible: !dialog.searching
                        spacing: 0

                        Repeater {
                            model: dialog.pinnedApps
                            delegate: XpMenuItem {
                                required property int index
                                required property var model
                                Layout.fillWidth: true
                                iconSource: model.decoration
                                iconSize: 32
                                bold: true
                                title: model.favoriteId === "preferred://browser" ? Str.t("internet")
                                    : model.favoriteId === "preferred://mail" ? Str.t("email") : model.display
                                subtitle: (model.favoriteId === "preferred://browser" || model.favoriteId === "preferred://mail") ? model.display : ""
                                itemModel: model
                                favoriteId: model.favoriteId ?? ""
                                favoritesModel: dialog.pinnedApps
                                sourceModel: dialog.pinnedApps
                                sourceIndex: index
                                onTriggered: {
                                    dialog.pinnedApps.trigger(index, "", null);
                                    kicker.closeMenu();
                                }
                            }
                        }

                        MenuSeparator {
                            Layout.fillWidth: true
                            dark: true
                        }

                        Repeater {
                            model: dialog.mfuSource
                            delegate: XpMenuItem {
                                required property int index
                                required property var model
                                visible: dialog.mfuRows.includes(index)
                                Layout.fillWidth: true
                                iconSource: model.decoration
                                iconSize: 32
                                title: model.display
                                itemModel: model
                                favoriteId: model.favoriteId ?? ""
                                favoritesModel: dialog.pinnedApps
                                sourceModel: dialog.mfuSource
                                sourceIndex: index
                                onTriggered: {
                                    sourceModel.trigger(index, "", null);
                                    kicker.closeMenu();
                                }
                            }
                        }
                    }

                    // "Wszystkie programy" na dole lewej kolumny
                    MenuSeparator {
                        anchors.bottom: allPrograms.top
                        anchors.bottomMargin: 2
                        width: parent.width
                        dark: true
                    }
                    XpMenuItem {
                        id: allPrograms
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        width: parent.width
                        height: 30
                        centered: true
                        bold: true
                        title: Str.t("allPrograms")
                        closesSubmenus: false
                        trailingIcon: menu.xp ? menu.xpRes + (hot ? "all_programs_arrow_hover.png" : "all_programs_arrow.png")
                                              : Qt.resolvedUrl("../images/allprograms.svg")
                        highlighted: dialog.allProgramsDialog !== null
                        onHoverDelay: dialog.openSubMenu("all", allPrograms, rootModel)
                        // ponowne kliknięcie zamyka podmenu
                        onTriggered: dialog.allProgramsDialog ? dialog.closeSubMenus() : dialog.openSubMenu("all", allPrograms, rootModel)
                    }
                }

                Rectangle {
                    id: rightPane
                    x: leftPane.width
                    width: parent.width - leftPane.width
                    height: parent.height
                    color: Str.c("right")
                    Rectangle {
                        visible: !menu.xp
                        width: 1; height: parent.height
                        color: Str.c("rightLine")
                    }
                    BorderImage {
                        anchors.fill: parent
                        visible: menu.xp
                        source: menu.xpRes + "start_places_border.png"
                        border { left: 1; top: 3; right: 6; bottom: 1 }
                    }

                    ColumnLayout {
                        id: rightColumn
                        x: 1; y: 6
                        width: parent.width - 1
                        spacing: 0

                        PlaceItem { title: Str.t("myDocuments"); iconName: "folder-documents"; bold: true; command: "mydocuments" }
                        PlaceItem {
                            id: recentItem
                            title: Str.t("myRecent"); iconName: "document-open-recent"; bold: true
                            submenu: true
                            highlighted: dialog.recentDialog !== null
                            onHoverDelay: dialog.openSubMenu("recent", recentItem, recentDocs)
                            onTriggered: dialog.recentDialog ? dialog.closeSubMenus() : dialog.openSubMenu("recent", recentItem, recentDocs)
                        }
                        PlaceItem { title: Str.t("myPictures"); iconName: "folder-pictures"; bold: true; command: "mypictures" }
                        PlaceItem { title: Str.t("myMusic"); iconName: "folder-music"; bold: true; command: "mymusic" }
                        PlaceItem { title: Str.t("myComputer"); iconName: "computer"; bold: true; command: "mycomputer" }
                        PlaceItem { title: Str.t("myNetwork"); iconName: "network-workgroup"; command: "mynetwork" }
                        MenuSeparator { Layout.fillWidth: true }
                        PlaceItem { title: Str.t("controlPanel"); iconName: "preferences-system"; command: "control" }
                        PlaceItem { title: Str.t("programAccess"); iconName: "preferences-desktop-default-applications"; command: "defaults" }
                        PlaceItem { title: Str.t("connectTo"); iconName: "network-wired"; command: "connect" }
                        PlaceItem { title: Str.t("printers"); iconName: "printer"; command: "printers" }
                        MenuSeparator { Layout.fillWidth: true }
                        PlaceItem { title: Str.t("help"); iconName: "help-browser"; command: "help" }
                        PlaceItem { title: Str.t("search"); iconName: "system-search"; command: "search" }
                        PlaceItem {
                            title: Str.t("run"); iconName: "system-run"
                            onTriggered: {
                                kicker.closeMenu();
                                runDialog.openDialog();
                            }
                        }
                    }
                }
            }

            // ---------------- stopka
            Rectangle {
                id: footer
                x: 1
                y: body.y + body.height
                width: parent.width - 2
                height: menu.xp ? 39 : 42
                gradient: menu.xp ? null : footerGradient
                color: "transparent"
                Image {
                    anchors.fill: parent
                    anchors.leftMargin: 4
                    anchors.rightMargin: 4
                    visible: menu.xp
                    source: menu.xpRes + "start_logoffpane_body.png"
                    fillMode: Image.Stretch
                }
                BorderImage {
                    anchors.fill: parent
                    visible: menu.xp
                    source: menu.xpRes + "start_logoffpane_border.png"
                    border { left: 4; top: 0; right: 4; bottom: 0 }
                }
                Gradient {
                    id: footerGradient
                    GradientStop { position: 0.00; color: "#4282d6" }
                    GradientStop { position: 0.03; color: "#3b85e0" }
                    GradientStop { position: 0.17; color: "#418ae3" }
                    GradientStop { position: 0.26; color: "#3786e4" }
                    GradientStop { position: 0.39; color: "#2e7ee1" }
                    GradientStop { position: 0.49; color: "#2374df" }
                    GradientStop { position: 0.62; color: "#196edb" }
                    GradientStop { position: 0.75; color: "#1468d5" }
                    GradientStop { position: 0.88; color: "#0f61cb" }
                    GradientStop { position: 1.00; color: "#0c58c0" }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    FooterButton {
                        text: Str.t("logOff")
                        icon: menu.xp ? menu.xpRes + "logoff_button.png" : Qt.resolvedUrl("../images/logoff.svg")
                        hoverIcon: menu.xp ? menu.xpRes + "logoff_button_hover.png" : ""
                        onClicked: {
                            kicker.closeMenu();
                            sessionManagement.requestLogout(Sessions.SessionManagement.ConfirmationMode.ForcePrompt);
                        }
                    }
                    FooterButton {
                        text: Str.t("turnOff")
                        icon: menu.xp ? menu.xpRes + "shutdown_button.png" : Qt.resolvedUrl("../images/turnoff.svg")
                        hoverIcon: menu.xp ? menu.xpRes + "shutdown_button_hover.png" : ""
                        onClicked: {
                            kicker.closeMenu();
                            sessionManagement.requestShutdown(Sessions.SessionManagement.ConfirmationMode.ForcePrompt);
                        }
                    }
                }
            }
        }
    }
}
