/*
    SPDX-FileCopyrightText: 2013 Aurélien Gâteau <agateau@kde.org>
    SPDX-FileCopyrightText: 2013-2015 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2017 Ivan Cukic <ivan.cukic@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

.pragma library
.import "strings.js" as Str

const launcherActionIds = ["addToDesktop", "addToTaskManager", "addToPanel"];

// Menu kontekstowe programu jak w XP: Otwórz, przypinanie do menu Start i paska zadań,
// skrót na pulpicie, a pod spodem akcje samego programu (nowe okno, edycja, odinstalowanie...).
// Kicker przypina tylko do standardowego Menedżera zadań Plasmy, więc jego akcje
// "Dodaj do..." zastępujemy własnymi (main.qml -> xp-pin).
function fillXpActionMenu(i18n, actionMenu, actionList, kicker, url, favoriteId) {
    const urlString = url ? String(url) : "";
    const favId = favoriteId ? String(favoriteId) : "";
    const isApp = urlString.endsWith(".desktop") || favId.endsWith(".desktop") || favId.startsWith("preferred://");
    const target = urlString.endsWith(".desktop") ? urlString : favId;
    const result = [];

    if (isApp) {
        result.push({ text: Str.t("openItem"), icon: "", actionId: "_xp_open", actionArgument: null });
        result.push({ type: "separator" });
        const favorites = kicker.pinnedFavorites;
        if (favId !== "" && favorites) {
            const pinned = favorites.isFavorite(favId);
            result.push({
                text: pinned ? Str.t("unpinStart") : Str.t("pinStart"),
                icon: pinned ? "window-unpin" : "window-pin",
                actionId: pinned ? "_kicker_favorite_remove" : "_kicker_favorite_add",
                actionArgument: { favoriteModel: favorites, favoriteId: favId }
            });
        }
        const onTaskbar = kicker.isPinnedToTaskbar(target);
        result.push({
            text: onTaskbar ? Str.t("unpinTaskbar") : Str.t("pinTaskbar"),
            icon: onTaskbar ? "window-unpin" : "window-pin",
            actionId: onTaskbar ? "_xp_taskbar_remove" : "_xp_taskbar_add",
            actionArgument: { kicker: kicker, target: target }
        });
        result.push({
            text: Str.t("addDesktop"),
            icon: "user-desktop",
            actionId: "_xp_desktop",
            actionArgument: { kicker: kicker, target: target }
        });
    }

    const own = (actionList ? Array.from(actionList) : []).filter(action =>
        !(action && launcherActionIds.includes(action.actionId)));
    // bez separatorów na początku, na końcu i podwójnych
    const cleaned = [];
    for (const action of own) {
        const sep = action && action.type === "separator";
        if (sep && (cleaned.length === 0 || cleaned[cleaned.length - 1].type === "separator")) {
            continue;
        }
        cleaned.push(action);
    }
    while (cleaned.length && cleaned[cleaned.length - 1].type === "separator") {
        cleaned.pop();
    }
    if (cleaned.length) {
        if (result.length) {
            result.push({ type: "separator" });
        }
        for (const action of cleaned) {
            result.push(action);
        }
    }

    actionMenu.actionList = result.length ? result : null;
}

function fillActionMenu(i18n, actionMenu, actionList, favoriteModel, favoriteId) {
    // Accessing actionList can be a costly operation, so we don't
    // access it until we need the menu.

    const favoriteActions = createFavoriteActions(i18n, favoriteModel, favoriteId);

    if (favoriteActions) {
        if (actionList && actionList.length > 0) {
            const actionListCopy = Array.from(actionList);
            // same logic as in kickoff's openActionMenu() in
            // AbstractKickoffItemDelegate
            // Insert favoriteActions before the "Add to" actions (called
            // "addLauncherActions" by libkicker)
            const firstAddToActionIndex = actionListCopy.findIndex((action) =>
                ["addToDesktop", "addToTaskManager", "addToPanel"].includes(action?.actionId),
            );
            if (firstAddToActionIndex >= 0) {
                actionListCopy.splice(firstAddToActionIndex, 0, ...favoriteActions);
            } else {
                // Or at the end (with a separator) if they're not found
                actionListCopy.push({ type: "separator" }, ...favoriteActions);
            }
            // actionList = actions.concat(actionList); // this crashes Qt O.o
            actionList = actionListCopy;
        } else {
            actionList = favoriteActions;
        }
    }

    actionMenu.actionList = actionList;
}

function createFavoriteActions(i18n, favoriteModel, favoriteId) {
    if (!favoriteModel || !favoriteModel.enabled || !favoriteId) {
        return null;
    }

    if (favoriteModel.activities === undefined ||
        favoriteModel.activities.activities.length <= 1) {
        const action = {};

        if (favoriteModel.isFavorite(favoriteId)) {
            action.text = i18n("Remove from Favorites");
            action.icon = "bookmark-remove";
            action.actionId = "_kicker_favorite_remove";
        } else if (favoriteModel.maxFavorites === -1 || favoriteModel.count < favoriteModel.maxFavorites) {
            action.text = i18n("Add to Favorites");
            action.icon = "bookmark-new";
            action.actionId = "_kicker_favorite_add";
        } else {
            return null;
        }

        action.actionArgument = {
            favoriteModel,
            favoriteId,
        };

        return [action];

    } else {
        const actions = [];

        const linkedActivities = favoriteModel.linkedActivitiesFor(favoriteId);

        const activities = favoriteModel.activities.activities;

        // Adding the item to link/unlink to all activities

        const linkedToAllActivities = linkedActivities.includes(":global");

        actions.push({
            text: i18n("On All Activities"),
            checkable: true,

            actionId: linkedToAllActivities
                ? "_kicker_favorite_remove_from_activity"
                : "_kicker_favorite_set_to_activity",

            checked: linkedToAllActivities,

            actionArgument: {
                favoriteModel,
                favoriteId,
                favoriteActivity: "",
            },
        });


        // Adding items for each activity separately

        const addActivityItem = (activityId, activityName) => {
            const linkedToThisActivity = linkedActivities.includes(activityId);

            actions.push({
                text: activityName,
                checkable: true,
                checked: linkedToThisActivity && !linkedToAllActivities,

                actionId:
                    // If we are on all activities, and the user clicks just one
                    // specific activity, unlink from everything else
                    linkedToAllActivities ? "_kicker_favorite_set_to_activity" :

                    // If we are linked to the current activity, just unlink from
                    // that single one
                    linkedToThisActivity ? "_kicker_favorite_remove_from_activity" :

                    // Otherwise, link to this activity, but do not unlink from
                    // other ones
                    "_kicker_favorite_add_to_activity",

                actionArgument: {
                    favoriteModel,
                    favoriteId,
                    favoriteActivity: activityId,
                },
            });
        };

        // Adding the item to link/unlink to the current activity

        addActivityItem(favoriteModel.activities.currentActivity, i18n("On the Current Activity"));

        actions.push({
            type: "separator",
            actionId: "_kicker_favorite_separator",
        });

        // Adding the items for each activity

        activities.forEach(activityId => {
            addActivityItem(activityId, favoriteModel.activityNameForId(activityId));
        });

        return [{
            text: i18n("Show in Favorites"),
            icon: "favorite",
            subActions: actions,
        }];
    }
}

function triggerAction(model, index, actionId, actionArgument) {
    if (actionId.startsWith("_kicker_favorite_")) {
        handleFavoriteAction(actionId, actionArgument);
        return;
    }

    if (actionId === "_xp_open") {
        model.trigger(index, "", null);
        return true;
    }

    if (actionId.startsWith("_xp_")) {
        actionArgument.kicker.xpAction(actionId, actionArgument.target);
        return actionId === "_xp_desktop";
    }

    const closeRequested = model.trigger(index, actionId, actionArgument);
    return closeRequested;
}

function handleFavoriteAction(actionId, actionArgument) {
    const { favoriteId, favoriteModel, favoriteActivity } = actionArgument;

    if (favoriteModel === null || favoriteId === null) {
        return null;
    }

    if (actionId === "_kicker_favorite_remove") {
        favoriteModel.removeFavorite(favoriteId);
    } else if (actionId === "_kicker_favorite_add") {
        favoriteModel.addFavorite(favoriteId);
    } else if (actionId === "_kicker_favorite_remove_from_activity") {
        favoriteModel.removeFavoriteFrom(favoriteId, favoriteActivity);
    } else if (actionId === "_kicker_favorite_add_to_activity") {
        favoriteModel.addFavoriteTo(favoriteId, favoriteActivity);
    } else if (actionId === "_kicker_favorite_set_to_activity") {
        favoriteModel.setFavoriteOn(favoriteId, favoriteActivity);
    }
}
