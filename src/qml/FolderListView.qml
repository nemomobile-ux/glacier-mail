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

import Nemo.Email 0.1
import Nemo.DBus 2.0
import org.nemomobile.glacier.mail 1.0

Page {
    id: folderListContainer

    DBusInterface {
        id: msyncd
        bus: DBusInterface.SessionBus
        service: "com.meego.msyncd"
        path: "/synchronizer"
        iface: "com.meego.msyncd"
    }

    Timer {
        id: refreshAfterSync
        interval: 10000
        repeat: false
        onTriggered: mailMessageModel.refresh()
    }

    function syncCurrentAccount() {
        var accountId = window.currentMailAccountId
        if (accountId > 0) {
            try {
                msyncd.call("start", [accountId])
                refreshAfterSync.restart()
                return
            } catch (e) {
                console.warn("msyncd sync failed, falling back to QMF:", e)
            }
        }
        emailAgent.synchronize(accountId)
    }

    headerTools:  HeaderToolsLayout {
        id: hTools
        title: currentAccountDisplayName + " " + currentFolderName
        showBackButton: true

        tools: [
            ToolButton{
                iconSource: "image://theme/refresh"
                active: emailAgent.synchronizing
                onClicked: {
                    if (!emailAgent.synchronizing) {
                        folderListContainer.syncCurrentAccount();
                    }
                }
            },
            ToolButton{
                iconSource: "image://theme/plus"
                onClicked: {
                    mailAttachmentModel.clear();
                    window.composeInTextMode = true;
                    pageStack.push(Qt.resolvedUrl("ComposerSheet.qml"))
                }
            }

        ]
    }

    Component.onCompleted: {
        window.currentFolderId = emailAgent.inboxFolderId(currentMailAccountId);
        mailMessageModel.setFolderId(window.currentFolderId);
        gettingMoreMessages = false;
    }

    property int dateSortKey: 1
    property int senderSortKey: 1
    property int subjectSortKey: 1
    property string chooseFolder: qsTr("Choose folder:")
    property string attachments: qsTr("Attachments")
    property bool gettingMoreMessages: false
    property bool inSelectMode: false
    property int numOfSelectedMessages: 0
    property int pendingOpenIndex: -1

    AsyncMailMessageListModel {
        id: mailMessageModel

        onFullMessageLoaded: function(index) {
            if (folderListContainer.pendingOpenIndex !== index) {
                return
            }
            folderListContainer.pendingOpenIndex = -1
            folderListContainer.openMessage(index)
        }
    }

    Connections {
        target: emailAgent
        function onSynchronizingChanged() {
            if (!emailAgent.synchronizing) {
                mailMessageModel.refresh()
            }
        }
    }

    ListModel {
        id: toModel
    }

    ListModel {
        id: ccModel
    }

    ListModel {
        id: attachmentsModel
    }

    function isDraftFolder()
    {
        return false;
        //        return folderListView.pageTitle.indexOf( qsTr("Drafts") ) != -1 ;
    }

    function openMessage(index)
    {
        var msg = mailMessageModel.getMessage(index)
        if (!msg || msg.messageId === undefined) {
            return
        }

        window.mailId = msg.messageId
        window.mailSubject = msg.subject
        window.mailSender = msg.sender
        window.mailTimeStamp = msg.timeStamp
        window.mailBody = msg.body
        window.mailQuotedBody = msg.quotedBody
        window.mailAttachments = msg.listOfAttachments
        window.numberOfMailAttachments = msg.numberOfAttachments
        window.mailRecipients = msg.recipients
        toListModel.init()
        window.mailCc = msg.cc
        ccListModel.init()
        window.mailBcc = msg.bcc
        bccListModel.init()
        window.currentMessageIndex = index
        mailAttachmentModel.init()
        emailAgent.markMessageAsRead(window.mailId)
        window.mailReadFlag = true

        if (isDraftFolder()) {
            window.editableDraft = true
            pageStack.push(Qt.resolvedUrl("ComposerSheet.qml"))
        } else {
            pageStack.push(Qt.resolvedUrl("ReadingView.qml"))
        }
    }

    /*PageHeader {
        MouseArea {
            anchors.fill: parent
            onClicked: {
                pageStack.openDialog(Qt.resolvedUrl("FolderSelectionDialog.qml"))
            }
        }
    }*/

    Label {
        text: qsTr("No messages in this folder")
        visible: !mailMessageModel.loading && messageListView.count == 0 && !emailAgent.synchronizing
        anchors.centerIn: parent
    }

    ListView {
        id: messageListView
        objectName: "messageList"
        anchors.fill: parent
        clip: true
        cacheBuffer: Math.max(0, height)
        visible: !mailMessageModel.loading
        model: mailMessageModel

        footer: Item {
            id: getMoreMessageRect
            height: 90
            width: messageListView.width
            visible: mailMessageModel.canFetchMore

            Button {
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                height: 45
                width: 300
                text: {
                    if(gettingMoreMessages)
                        return  qsTr("Getting more messages")
                    else
                        return  qsTr("Get more messages")
                }
                onClicked: {
                    gettingMoreMessages = true;
                    emailAgent.getMoreMessages(window.currentFolderId);
                }
            }
        }

        delegate: ListViewItemWithActions {
            id: dinstance
            icon: readStatus ? "image://theme/envelope-open-o" : "image://theme/envelope-o"
            label: senderDisplayName != "" ? senderDisplayName : senderEmailAddress
            description:  subject

            Image{
                id: attachIcon
                visible: numberOfAttachments
                source: "image://theme/paperclip?" + Theme.textColor
                height: parent.height/3
                width: height
                anchors{
                    left: parent.left
                    leftMargin: height/2
                    top: parent.top
                }
            }

            onClicked: {
                if (inSelectMode)
                {
                    if (selected)
                    {
                        mailMessageModel.deSelectMessage(index);
                        --folderListContainer.numOfSelectedMessages;
                    }
                    else
                    {
                        mailMessageModel.selectMessage(index);
                        ++folderListContainer.numOfSelectedMessages;
                    }
                }
                else
                {
                    folderListContainer.pendingOpenIndex = index
                    mailMessageModel.requestFullMessage(index)
                }
            }
            /*onPressAndHold: {
                if (inSelectMode)
                    return;
                window.mailId = messageId;
                window.mailReadFlag = readStatus;
                window.currentMessageIndex = index;
                pageStack.openDialog(Qt.resolvedUrl("MessageContextMenu.qml"))
            }*/
        }

        ScrollDecorator {
            flickable: parent
        }
    }

    Spinner{
        id: syncSpiner
        visible: mailMessageModel.loading || (emailAgent.synchronizing && messageListView.count === 0)
        anchors.centerIn: parent
    }
}
