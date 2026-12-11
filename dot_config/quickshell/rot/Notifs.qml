pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs

Singleton {
    id: root

    readonly property alias dnd: saved.dnd
    readonly property alias history: saved.history
    // notifications stay tracked after their banner hides so history can still run their actions
    readonly property var banners: server.trackedNotifications.values.filter(n => !kept.hidden.includes("," + n.id + ",")).reverse()

    function plain(text) {
        return (text ?? "").replace(/<[^>]*>/g, "").replace(/&amp;/g, "&").replace(/&lt;/g, "<").replace(/&gt;/g, ">").trim();
    }

    // icon names, absolute paths and image:// urls all show up in the wild
    function iconUrl(icon) {
        if (!icon)
            return "";
        if (icon.startsWith("/"))
            return "file://" + icon;
        if (icon.includes("://"))
            return icon;
        return Quickshell.iconPath(icon, true);
    }

    function appIcon(n) {
        const name = (n.desktopEntry || n.appName).toLowerCase();
        const app = DesktopEntries.heuristicLookup(name) ?? DesktopEntries.applications.values.find(a => a.name.toLowerCase() === name);
        return iconUrl(n.appIcon) || iconUrl(app?.icon ?? "");
    }

    function toggleDnd() {
        saved.dnd = !saved.dnd;
        file.writeAdapter();
    }

    // transient ones never reach history, so nothing else would ever let them go
    function hide(n) {
        if (n.transient)
            n.expire();
        else
            kept.hidden += n.id + ",";
    }

    function clear(app) {
        for (const n of server.trackedNotifications.values.slice())
            if (app === undefined || (n.appName || "Unknown") === app)
                n.dismiss();
        saved.history = app === undefined ? [] : saved.history.filter(h => h.app !== app);
        file.writeAdapter();
    }

    // ids restart with the shell, so the summary has to match too
    function open(entry) {
        const live = server.trackedNotifications.values.find(n => n.id === entry.id && plain(n.summary) === entry.summary);
        const action = live?.actions.find(a => a.identifier === "default");
        if (action)
            action.invoke();
        else
            DesktopEntries.heuristicLookup(entry.app)?.execute();
        remove(entry);
    }

    function remove(entry) {
        server.trackedNotifications.values.find(n => n.id === entry.id && plain(n.summary) === entry.summary)?.dismiss();
        saved.history = saved.history.filter(h => h.time !== entry.time || h.summary !== entry.summary);
        file.writeAdapter();
    }

    NotificationServer {
        id: server

        actionsSupported: true
        imageSupported: true
        bodySupported: true
        bodyMarkupSupported: false

        onNotification: n => {
            if (!n.transient) {
                const entry = { id: n.id, time: Date.now(), app: n.appName || "Unknown", icon: root.appIcon(n), summary: root.plain(n.summary), body: root.plain(n.body) };
                saved.history = [entry].concat(saved.history).slice(0, 100);
                file.writeAdapter();
            }
            n.tracked = true;
            for (const old of server.trackedNotifications.values.slice(0, -100))
                old.expire();
            if (root.dnd)
                root.hide(n);
            else
                Sound.play("notification");
        }
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", Quickshell.env("HOME") + "/.local/state/rot"])

    // notifications survive a reload, so which banners were already shown has to as well
    PersistentProperties {
        id: kept
        reloadableId: "notifs"
        // ids of banners already shown, as ",1,2,"; a js object can't be carried over a reload
        property string hidden: ","
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.local/state/rot/notifications.json"
        printErrors: false
        blockLoading: true

        JsonAdapter {
            id: saved
            property bool dnd: false
            property var history: []
        }
    }
}
