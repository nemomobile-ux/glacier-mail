/* Copyright (C) 2018-2021 Chupligin Sergey <neochapay@gmail.com>
 * Copyright 2011 Intel Corporation.
 *
 * This program is licensed under the terms and conditions of the
 * Apache License, version 2.0.  The full text of the Apache License is at
 * http://www.apache.org/licenses/LICENSE-2.0
 */

import QtQuick

import QtQuick.Controls
import Nemo
import Nemo.Controls
import Nemo.DBus 2.0

import Nemo.Email 0.1

Page {
    id: container

    signal topicTriggered(int index)
    property alias currentTopic: listView.currentIndex
    property alias interactive: listView.interactive
    property alias model: listView.model

    property bool startupAccountChecked: false

    function openAccountByIndex(accountIndex) {
        listView.currentIndex = accountIndex
        window.currentMailAccountId = mailAccountListModel.accountId(accountIndex)
        window.currentMailAccountIndex = accountIndex
        window.currentAccountDisplayName = mailAccountListModel.displayName(accountIndex)
        window.folderListViewTitle = window.currentAccountDisplayName + " Inbox"
        window.currentFolderId = emailAgent.inboxFolderId(window.currentMailAccountId)
        window.currentFolderName = "Inbox"
        pageStack.push(Qt.resolvedUrl("FolderListView.qml"))
    }

    function maybeOpenSingleAccount() {
        if (startupAccountChecked) {
            return
        }
        var accountCount = mailAccountListModel.allDisplayNames().length
        if (accountCount === 0) {
            return
        }
        if (accountCount === 1) {
            startupAccountChecked = true
            openAccountByIndex(0)
            return
        }
        startupAccountChecked = true
    }

    function openAccountsSettings() {
        settingsInterface.call("openSettingsPage", ["accounts", ""])
    }

    Component.onCompleted: {
        maybeOpenSingleAccount()
    }

    Connections {
        target: mailAccountListModel
        function onAccountsAdded() {
            maybeOpenSingleAccount()
        }
    }

    DBusInterface {
        id: settingsInterface
        service: "org.nemomobile.qmlsettings"
        path: "/"
        iface: "org.nemomobile.qmlsettings"
    }

    DBusInterface {
        id: msyncd
        bus: DBusInterface.SessionBus
        service: "com.meego.msyncd"
        path: "/synchronizer"
        iface: "com.meego.msyncd"
    }

    function syncAllAccounts() {
        var started = false
        var count = listView.count
        for (var i = 0; i < count; i++) {
            var accountId = mailAccountListModel.accountId(i)
            if (accountId > 0) {
                try {
                    msyncd.call("start", [accountId])
                    started = true
                } catch (e) {
                    console.warn("msyncd start failed for account", accountId, e)
                }
            }
        }
        if (!started && !emailAgent.synchronizing) {
            emailAgent.accountsSyncInbox()
        }
    }

    headerTools:  HeaderToolsLayout {
        id: hTools
        title: qsTr("Mail")
        tools: [
            ToolButton{
                iconSource: "image://theme/refresh"
                active: emailAgent.synchronizing

                onClicked: {
                    if (!emailAgent.synchronizing) {
                        container.syncAllAccounts();
                    }
                }
            },
            ToolButton{
                iconSource: "image://theme/plus"
                onClicked: {
                    container.openAccountsSettings()
                }
            }
        ]
    }

    Column {
        anchors.centerIn: parent
        spacing: Theme.itemSpacingMedium
        visible: listView.count == 0
        width: parent.width - Theme.itemSpacingLarge * 2

        Label {
            id: noAccountLabel
            text: qsTr("No accounts configured")
            wrapMode: Text.WordWrap
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
        }

        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            text: qsTr("Add account")
            onClicked: {
                container.openAccountsSettings()
            }
        }
    }

    ListView {
        id: listView
        objectName: "accountList"
        anchors.fill: parent
        clip: true
        model: mailAccountListModel

        onCurrentIndexChanged: container.topicTriggered(currentIndex)

        delegate: ListViewItemWithActions {
            id: accountItem

            Component.onCompleted: {
                if (index == 0) {
                    window.currentAccountDisplayName = displayName;
                    window.currentMailAccountId = mailAccountId;
                }
            }

            label: formatLabel()
            description:
                 (emailAgent.currentSynchronizingAccountId === mailAccountListModel.accountId(index)) ? qsTr("Synchronizing") :
                (model.lastSynchronized === 0) ? qsTr("Not synchronized") : model.lastSynchronized
            iconVisible: false

            function formatLabel() {

                if(unreadCount > 0) {
                    return qsTr("%1 (unread %2)").arg(emailAddress, unreadCount)
                }
                return emailAddress

            }

            onClicked: {
                container.openAccountByIndex(index)
            }
        }
    }
}
