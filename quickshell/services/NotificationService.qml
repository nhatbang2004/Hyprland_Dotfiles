pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

// Notification backend: snapshot of every tracked notification, unseen
// conversation count for the bell badge, DND switch and the screen whose
// history panel is open.
Singleton {
    id: root

    // Newest first. Snapshots outlive the D-Bus objects they came from.
    property var list: []

    readonly property int count: list.length
    readonly property var groupNames: {
        const names = [];
        for (const n of list) {
            if (!names.includes(n.appName))
                names.push(n.appName);
        }
        return names;
    }

    // Notifications currently on screen (newest first)
    readonly property var popups: list.filter(n => n.popup)
    readonly property int activePopupCount: popups.length

    // DND is persisted across shell restarts
    readonly property bool dndEnabled: dnd.enabled

    // Screen whose bell popup is open, "" when closed.
    property string historyScreen: ""
    readonly property bool historyOpen: historyScreen !== ""

    // One badge per conversation (app + summary), not per notification.
    readonly property int unseenCount: {
        if (historyOpen)
            return 0;
        const since = seen.at;
        const counted = [];
        let unseen = 0;
        for (const n of list) {
            const key = root.conversationKey(n);
            if (counted.includes(key))
                continue;
            counted.push(key);
            if (n.time.getTime() > since)
                unseen++;
        }
        return unseen;
    }

    PersistentProperties {
        id: seen
        reloadableId: "notificationSeen"

        property real at: 0
    }

    PersistentProperties {
        id: dnd
        reloadableId: "notificationDnd"

        property bool enabled: false
    }

    function conversationKey(n: var): string {
        return n.appName + "\n" + n.summary;
    }

    // Resolves an app icon (theme name) or an image (path/URL) to a source
    // that QtQuick.Image can load. Empty when nothing matches.
    function iconSource(icon: string): string {
        if (!icon)
            return "";
        if (icon.startsWith("/"))
            return "file://" + icon;
        if (icon.includes("://"))
            return icon;
        const path = Quickshell.iconPath(icon, true);
        return path ? "file://" + path : "";
    }

    function markSeen(): void {
        seen.at = Date.now();
    }

    function openHistory(screenName: string): void {
        markSeen();
        historyScreen = screenName;
    }

    function closeHistory(): void {
        if (historyOpen)
            markSeen();
        historyScreen = "";
    }

    function toggleHistory(screenName: string): void {
        if (historyScreen === screenName)
            closeHistory();
        else
            openHistory(screenName);
    }

    function setDnd(enabled: bool): void {
        if (dndEnabled === enabled)
            return;
        dnd.enabled = enabled;
    }

    function toggleDnd(): void {
        setDnd(!dndEnabled);
    }

    function activate(n: var): void {
        const action = n.actions.find(a => a.identifier === "default");
        if (action)
            action.invoke();
        n.close();
    }

    function clearAll(): void {
        for (const n of list.slice())
            n.close();
    }

    function trimPopups(): void {
        const visible = popups.filter(n => !n.exiting);
        for (let i = Config.notifMaxPopups; i < visible.length; i++)
            visible[i].hidePopup();
    }

    function dismissConversation(key: string): void {
        for (const n of list.filter(n => conversationKey(n) === key))
            n.close();
    }

    // A click on a popup opens the history on that screen.
    function showConversation(key: string, screenName: string): void {
        void key;
        openHistory(screenName);
    }

    // ========================================================================
    // NOTIFICATION SERVER
    // ========================================================================

    NotificationServer {
        id: server

        keepOnReload: true
        persistenceSupported: true
        actionsSupported: true
        actionIconsSupported: true
        bodyHyperlinksSupported: true
        bodyImagesSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        inlineReplySupported: true

        onNotification: notif => {
            notif.tracked = true;
            const data = notifComponent.createObject(root, { "notification": notif });
            root.list = [data, ...root.list];

            // Critical ones always pop up; the rest respect DND and the
            // history being open.
            const critical = notif.urgency === NotificationUrgency.Critical;
            if (!notif.lastGeneration && (critical || (!root.dndEnabled && !root.historyOpen)))
                data.showPopup();
        }
    }

    Component {
        id: notifComponent

        NotifData {}
    }

    component NotifData: QtObject {
        id: data

        required property Notification notification

        property date time: new Date()
        property string appName: ""
        property string appIcon: ""
        property string summary: ""
        property string body: ""
        property string image: ""
        property int urgency: NotificationUrgency.Normal
        property var actions: []
        property bool closed: false

        // Popup state, driven by NotificationOverlay
        property bool popup: false
        property bool exiting: false
        property bool held: false
        property bool isTransient: false
        property bool resident: false
        property real expireTimeout: 0
        property real timeLeft: 1

        readonly property bool isCritical: urgency === NotificationUrgency.Critical
        readonly property int timeout: isCritical ? 0 : (expireTimeout > 0 ? expireTimeout : Config.notifTimeout)

        readonly property NumberAnimation expireAnim: NumberAnimation {
            target: data
            property: "timeLeft"
            from: 1
            to: 0
            duration: data.timeout
            paused: data.held
            onFinished: data.hidePopup()
        }

        readonly property Timer exitTimer: Timer {
            interval: Config.animDuration
            onTriggered: data.finishExit()
        }

        function refresh(): void {
            appName = notification.appName || "System";
            summary = notification.summary || "";
            body = notification.body || "";
            image = notification.image || "";
            appIcon = notification.appIcon || notification.desktopEntry || "";
            urgency = notification.urgency;
            resident = notification.resident;
            isTransient = notification.transient;
            expireTimeout = notification.expireTimeout;
            actions = notification.actions.map(a => ({
                        "identifier": a.identifier,
                        "text": a.text,
                        "invoke": () => a.invoke()
                    }));
        }

        function showPopup(): void {
            exitTimer.stop();
            exiting = false;
            popup = true;
            expireAnim.stop();
            timeLeft = 1;
            if (timeout > 0)
                expireAnim.start();
            root.trimPopups();
        }

        function hidePopup(): void {
            if (!popup || exiting)
                return;
            expireAnim.stop();
            exiting = true;
            exitTimer.restart();
        }

        function finishExit(): void {
            exiting = false;
            popup = false;
            if (isTransient)
                close();
        }

        function close(): void {
            if (closed)
                return;
            closed = true;
            expireAnim.stop();
            exitTimer.stop();
            popup = false;
            root.list = root.list.filter(n => n !== data);
            notification.dismiss();
            destroy(Config.animDuration);
        }

        readonly property Connections conn: Connections {
            target: data.notification

            function onSummaryChanged() {
                data.refresh();
                data.time = new Date();
            }
            function onBodyChanged() {
                data.refresh();
            }
            function onClosed() {
                data.close();
            }
        }

        Component.onCompleted: refresh()
    }
}
