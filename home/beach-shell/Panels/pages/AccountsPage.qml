// Calendar accounts: the ones you have, and adding one.
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets

Page {
    id: root
    title: "Calendars and to-dos"
    property string kind: Agenda.accounts.length === 0 && Agenda.endotitre ? "endotitre" : "ics"
    property string again: "" // id of the account being signed in again
    property string problem: ""
    property bool busy: false
    readonly property var icons: ({ ics: "link", caldav: "cloud", endotitre: "event_note" })
    readonly property var servers: [["Nextcloud", ""], ["iCloud", "https://caldav.icloud.com"], ["Infomaniak", "https://sync.infomaniak.com"]]
    readonly property bool ready: !busy && (kind === "endotitre" || address.text) && (kind === "ics" || (user.text && password.text)) && (kind !== "endotitre" || code.text)

    function choose(k) {
        kind = k;
        again = problem = "";
        for (const f of [address, user, password, code, name])
            f.text = "";
    }

    function signIn(account) {
        choose(account.kind);
        again = account.id;
        address.text = account.url;
        user.text = account.user;
        (account.kind === "ics" ? address : password).input.forceActiveFocus();
    }

    function submit() {
        if (!ready)
            return;
        busy = true;
        problem = "";
        Agenda.run("add", {
            kind,
            id: again,
            url: kind === "endotitre" ? Agenda.endotitre : address.text,
            user: user.text,
            password: password.text,
            code: code.text,
            name: name.text
        }, error => {
            // the panel may have been closed meanwhile
            if (!root)
                return;
            busy = false;
            if (error) {
                problem = error;
                code.text = "";
            } else
                choose("ics");
        });
    }

    Component.onCompleted: {
        if (Agenda.picked) {
            choose("ics");
            address.text = Agenda.picked;
            Agenda.picked = "";
        }
    }

    Repeater {
        model: Agenda.accounts
        ListRow {
            required property var modelData
            width: parent.width
            icon: root.icons[modelData.kind]
            title: modelData.name
            sub: modelData.error ?? (Agenda.calendars.filter(c => c.account === modelData.id).map(c => c.name).filter(n => n !== modelData.name).join(", "))
            Btn {
                visible: modelData.signIn ?? false
                icon: "login"
                text: "Sign in"
                onClicked: root.signIn(modelData)
            }
            Btn {
                icon: "delete"
                color: "transparent"
                onClicked: Agenda.run("remove", { id: modelData.id })
            }
        }
    }

    Label {
        height: 40
        text: root.again ? "Sign in again" : "Add a calendar"
        color: Theme.primary
    }
    Row {
        spacing: 6
        Btn {
            icon: root.icons.ics
            text: "Link or file"
            active: root.kind === "ics"
            onClicked: root.choose("ics")
        }
        Btn {
            icon: root.icons.caldav
            text: "CalDAV"
            active: root.kind === "caldav"
            onClicked: root.choose("caldav")
        }
        Btn {
            visible: Agenda.endotitre
            icon: root.icons.endotitre
            text: "Endotitre"
            active: root.kind === "endotitre"
            onClicked: root.choose("endotitre")
        }
    }
    Label {
        width: parent.width
        wrapMode: Text.WordWrap
        elide: Text.ElideNone
        topPadding: 4
        bottomPadding: 4
        color: Theme.dim
        text: ({
            ics: "Google Calendar: Settings > your calendar > Secret address in iCal format. Outlook, school timetables and others have a link too. Read-only.",
            caldav: "Calendars and task lists. With two-factor login, use an app password from your account's security settings.",
            endotitre: "Your calendars and to-dos from " + Agenda.endotitre.replace(/^https?:\/\/(www\.)?/, "") + ". Your password isn't saved; it asks you to sign in again every 30 days."
        })[root.kind]
    }
    Row {
        visible: root.kind === "caldav"
        spacing: 6
        Repeater {
            model: root.servers
            Btn {
                required property var modelData
                text: modelData[0]
                active: modelData[1] !== "" && address.text === modelData[1]
                onClicked: {
                    address.text = modelData[1];
                    (modelData[1] ? user : address).input.forceActiveFocus();
                }
            }
        }
    }
    Row {
        visible: root.kind !== "endotitre"
        width: parent.width
        spacing: 6
        Field {
            id: address
            width: parent.width - (file.visible ? file.width + 6 : 0)
            icon: "link"
            hint: root.kind === "ics" ? "https://... or webcal://..." : "https://cloud.example.com"
            onAccepted: root.kind === "ics" ? root.submit() : user.input.forceActiveFocus()
        }
        Btn {
            id: file
            visible: root.kind === "ics"
            height: 40
            icon: "folder_open"
            text: "File"
            onClicked: Agenda.pickFile()
        }
    }
    Field {
        id: user
        visible: root.kind !== "ics"
        width: parent.width
        icon: "person"
        hint: "User name"
        input.KeyNavigation.tab: password.input
        onAccepted: password.input.forceActiveFocus()
    }
    Field {
        id: password
        visible: root.kind !== "ics"
        width: parent.width
        icon: "key"
        hint: root.kind === "caldav" ? "Password or app password" : "Password"
        password: true
        input.KeyNavigation.tab: root.kind === "endotitre" ? code.input : name.input
        onAccepted: root.kind === "endotitre" ? code.input.forceActiveFocus() : root.submit()
    }
    Field {
        id: code
        visible: root.kind === "endotitre"
        width: parent.width
        icon: "pin"
        hint: "Code from your authenticator app"
        onAccepted: root.submit()
    }
    Field {
        id: name
        visible: root.kind !== "endotitre" && !root.again
        width: parent.width
        icon: "label"
        hint: "Name (optional)"
        onAccepted: root.submit()
    }
    Label {
        visible: root.problem
        width: parent.width
        wrapMode: Text.WordWrap
        elide: Text.ElideNone
        text: root.problem
        color: Theme.error
    }
    Btn {
        icon: root.again ? "login" : "add"
        text: root.busy ? "Checking..." : root.again ? "Sign in" : "Add"
        enabled: root.ready
        onClicked: root.submit()
    }
}
