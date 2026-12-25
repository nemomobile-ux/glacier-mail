/*
 * Copyright 2011 Intel Corporation.
 * Copyright (C) 2021 Chupligin Sergey <neochapay@gmail.com>
 *
 * This program is licensed under the terms and conditions of the
 * Apache License, version 2.0.  The full text of the Apache License is at 	
 * http://www.apache.org/licenses/LICENSE-2.0
 */

import QtQuick
import QtQuick.Controls
import Nemo
import Nemo.Controls

import "settings.js" as Settings

import Nemo.Dialogs

Page {
    id: detailScreen
    property variant overlay: null
    property var emailAccount

    headerTools:  HeaderToolsLayout {
        id: hTools
        title: qsTr("Account Details")
        showBackButton: true
    }

    Flickable {
        id: detailFlick
        clip: true
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: buttonBar.top
        contentWidth: content.width
        contentHeight: content.height
        flickableDirection: Flickable.VerticalFlick
        Item {
            width: detailScreen.width
            Column {
                id: content
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 20
                spacing: 10
                Label {
                    font.weight: Font.Bold
                    text: qsTr("Account details")
                }
                Label {
                    text: qsTr("Account: %1").arg(emailAccount.description)
                }
                Label {
                    text: qsTr("Name: %1").arg(emailAccount.name)
                }
                Label {
                    text: qsTr("Email address: %1").arg(emailAccount.address)
                }
                Item {
                    width: 1
                    height: 20
                }
                Label {
                    text: qsTr("Receiving:")
                }
                Label {
                    id: serverTypeLabel
                    text: qsTr("Server type: %1").arg(Settings.serviceName(emailAccount.recvType))
                }
                Label {
                    text: qsTr("Server address: %1").arg(emailAccount.recvServer)
                }
                Label {
                    text: qsTr("Port: %1").arg(emailAccount.recvPort)
                }
                Label {
                    id: recvSecurityLabel
                    text: qsTr("Security: %1").arg(Settings.encryptionName(emailAccount.recvSecurity))
                }
                Label {
                    text: qsTr("Username: %1").arg(emailAccount.recvUsername)
                }
                Item {
                    width: 1
                    height: 20
                }
                Label {
                    text: qsTr("Sending:")
                }
                Label {
                    text: qsTr("Server address: %1").arg(emailAccount.sendServer)
                }
                Label {
                    text: qsTr("Port: %1").arg(emailAccount.sendPort)
                }
                Label {
                    text: qsTr("Authentication: %1").arg(Settings.authenticationName(emailAccount.sendAuth))
                }
                Label {
                    text: qsTr("Security: %1").arg(Settings.encryptionName(emailAccount.sendSecurity))
                }
                Label {
                    text: qsTr("Username: %1").arg(emailAccount.sendUsername)
                }
            }
        }

        Component.onCompleted: {
/*            contentY = detailsSaveRestoreState.restoreRequired ?
                        detailsSaveRestoreState.value("email-details-detailFlick-contentY") : 0;*/
        }
    }
    QueryDialog {
        id: verifyCancel
        acceptText: qsTr ("Yes")
        cancelText: qsTr ("No")
        headingText: qsTr ("Discard changes")
        subLabelText: qsTr ("You have made changes to your settings. Are you sure you want to cancel?")
        onAccepted: pageStack.pop(null)
    }

    Dialog {
        id: errorDialog
        acceptText: qsTr("OK")
        headingText: qsTr("Error")
        subLabelText: qsTr("Error %1: %2").arg(emailAccount.errorCode).arg(emailAccount.errorMessage)
        onAccepted: errorDialog.close()
    }

    // spinner overlay
    Spinner {
        id: spinner
        anchors.centerIn: parent
        visible: running
        property bool running: false
    }

    // Like the buttons of the Nemo dialogs
    Item {
        id: buttonBar
        anchors.bottom: parent.bottom
        width: parent.width
        height: Theme.itemHeightLarge + Theme.itemSpacingSmall * 2

        Row {
            anchors.fill: parent
            anchors.margins: Theme.itemSpacingSmall
            spacing: Theme.itemSpacingSmall

            Button {
                objectName: "detailsCancelButton"
                width: (parent.width - parent.spacing * 2) / 3
                height: parent.height
                text: qsTr("Cancel")
                onClicked: {
                    verifyCancel.open();
                }
            }
            Button {
                width: (parent.width - parent.spacing * 2) / 3
                height: parent.height
                text: qsTr("Manual Edit")
                onClicked: pageStack.pop()
            }
            Button {
                objectName: "detailsNextButton"
                width: (parent.width - parent.spacing * 2) / 3
                height: parent.height
                primary: true
                text: qsTr("Next")
                enabled: !spinner.running
                onClicked: {
                    if (emailAccount.save()) {
                        spinner.running = true;
                        emailAccount.test();
                    } else {
                        errorDialog.open();
                    }
                }
                Connections {
                    target: emailAccount
                    function onTestSucceeded() {
                        spinner.running = false;
                        pageStack.pop(null);
                    }
                    function onTestFailed() {
                        spinner.running = false;
                        errorDialog.open();
                        emailAccount.remove();
                    }
                }
            }
        }
    }

/*    SaveRestoreState {
        id: detailsSaveRestoreState
        onSaveRequired: {
            setValue("email-details-detailFlick-contentY",detailFlick.contentY);
            setValue("email-details-verifyCancel-visible",verifyCancel.visible);
            setValue("email-details-errorDialog-visible",errorDialog.visible);
            sync();
        }
    }*/

    Component.onCompleted: {
        /*if(detailsSaveRestoreState.restoreRequired) {
            if(detailsSaveRestoreState.value("email-details-verifyCancel-visible") == "true") {
                verifyCancel.open();
            } else if(detailsSaveRestoreState.value("email-details-errorDialog-visible") == "true") {
                errorDialog.show();
            }
        }*/
    }
}
