/*
 * Copyright 2011 Intel Corporation.
 * Copyright (C) 2018-2021 Chupligin Sergey <neochapay@gmail.com>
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

Page {
    id: manualSettingsPage
    property string message

    property var emailAccount

    headerTools:  HeaderToolsLayout {
        id: hTools
        title: qsTr("Receiving settings")
        showBackButton: true
    }

    Component.onCompleted: {
        emailAccount.recvType = Settings.serviceCodes[serverType.currentIndex];
        autoCompliteTable();
    }

    // A new server type starts with an empty configuration: the fields fill it again
    function setServerType(index) {
        var serverName = emailAccount.address.split("@")[1];
        if (recvPortField.text === Settings.defaultPorts[serverType.currentIndex]) {
            recvPortField.text = Settings.defaultPorts[index];
        }
        if (recvServerField.text === Settings.serverPrefixes[serverType.currentIndex] + serverName) {
            recvServerField.text = Settings.serverPrefixes[index] + serverName;
        }
        serverType.currentIndex = index;
        emailAccount.recvType = Settings.serviceCodes[index];
        emailAccount.recvServer = recvServerField.text;
        emailAccount.recvPort = recvPortField.text;
        emailAccount.recvSecurity = security.currentIndex;
        emailAccount.recvUsername = recvUsernameField.text;
        emailAccount.recvPassword = recvPasswordField.text;
    }

    function autoCompliteTable() {
        var userName = emailAccount.address.split("@")[0];
        var serverName = emailAccount.address.split("@")[1];
// PORT FIELD
        if(recvPortField.text == "") {
            recvPortField.text = Settings.defaultPorts[serverType.currentIndex]
        }
//SERVER NAME
        if(recvServerField.text == "") {
            recvServerField.text = Settings.serverPrefixes[serverType.currentIndex] + serverName;
        }
//SECURITY: SSL
        if(emailAccount.recvSecurity == "") {
            emailAccount.recvSecurity = "1"
            security.currentIndex = 1
        }
        if(emailAccount.sendSecurity == "") {
            emailAccount.sendSecurity = "1"
            sendingSecurity.currentIndex = 1
        }
//AUTHENTICATION: LOGIN
        if(emailAccount.sendAuth == "") {
            emailAccount.sendAuth = "1"
            sendAuthField.currentIndex = 1
        }
//USER NAME
        if(recvUsernameField.text == "") {
            recvUsernameField.text = userName
        }
//USER PASSWORD
        if(recvPasswordField.text == "") {
            recvPasswordField.text = emailAccount.password
        }

//SEND SERVER
        if(sendServerField.text == "") {
            sendServerField.text = "smtp."+serverName
        }
//SEND USER
        if(sendUsernameField.text == "") {
            sendUsernameField.text = userName
        }
//SEND PASSWORD
        if(sendPasswordField.text == "") {
            sendPasswordField.text = emailAccount.password
        }
    }

    ScrollDecorator{
        id: decorator
        flickable: manualFlick
    }

    Flickable {
        id: manualFlick
        clip: true

        width: parent.width
        height: parent.height-buttonBar.height

        flickableDirection: Flickable.VerticalFlick
        contentHeight: settingsColumn.height

        Column {
            id: settingsColumn
            width: parent.width
            spacing: Theme.itemSpacingMedium

            Label{
                text: qsTr("Server settings")
            }

            GlacierRoller {
                id: serverType
                label: qsTr("Server type")
                width: parent.width - Theme.itemSpacingMedium*2
                model: Settings.serviceModel
                currentIndex: 1
                onSelect: function(currentItem) { setServerType(currentItem) }
                delegate: GlacierRollerItem{
                    Text{
                        height: Theme.itemHeightMedium
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (serverType.activated && serverType.currentIndex === index)
                    }
                }
            }

            TextField {
                id: recvServerField
                placeholderText: qsTr("Server address")
                width: parent.width - Theme.itemSpacingMedium*2
                text: emailAccount.recvServer
                inputMethodHints: Qt.ImhNoAutoUppercase
                onTextChanged: emailAccount.recvServer = text
            }
            TextField {
                id: recvPortField
                placeholderText: qsTr("Port")
                width: parent.width - Theme.itemSpacingMedium*2
                text: emailAccount.recvPort
                inputMethodHints: Qt.ImhDigitsOnly
                onTextChanged: emailAccount.recvPort = text
            }
            GlacierRoller {
                id: security
                label: qsTr("Security")
                width: parent.width - Theme.itemSpacingMedium*2
                model: Settings.encryptionModel
                currentIndex: Number(emailAccount.recvSecurity)
                onSelect: function(currentItem) { emailAccount.recvSecurity = currentItem }
                delegate: GlacierRollerItem{
                    Text{
                        height: Theme.itemHeightMedium
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (security.activated && security.currentIndex === index)
                    }
                }
            }
            TextField {
                id: recvUsernameField
                placeholderText: qsTr("Username")
                width: parent.width - Theme.itemSpacingMedium*2
                text: emailAccount.recvUsername
                inputMethodHints: Qt.ImhNoAutoUppercase
                onTextChanged: emailAccount.recvUsername = text
            }
            TextField {
                id: recvPasswordField
                placeholderText: qsTr("Password")
                width: parent.width - Theme.itemSpacingMedium*2
                text: emailAccount.recvPassword
                onTextChanged: emailAccount.recvPassword = text
                echoMode: TextInput.Password
            }

            Label {
                text: qsTr("Sending settings")
            }

            TextField {
                id: sendServerField
                placeholderText: qsTr("Server address")
                width: parent.width - Theme.itemSpacingMedium*2
                text: emailAccount.sendServer
                inputMethodHints: Qt.ImhNoAutoUppercase
                onTextChanged: emailAccount.sendServer = text
            }
            TextField {
                id: sendPortField
                placeholderText: qsTr("Port")
                width: parent.width - Theme.itemSpacingMedium*2
                text: emailAccount.sendPort != "" ? emailAccount.sendPort : "465"
                inputMethodHints: Qt.ImhDigitsOnly
                onTextChanged: emailAccount.sendPort = text
            }
            GlacierRoller {
                id: sendAuthField
                label: qsTr("Authentication")
                width: parent.width - Theme.itemSpacingMedium*2
                model: Settings.authenticationModel
                currentIndex: Number(emailAccount.sendAuth)
                onSelect: function(currentItem) { emailAccount.sendAuth = currentItem }
                delegate: GlacierRollerItem{
                    Text{
                        height: Theme.itemHeightLarge
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (sendAuthField.activated && sendAuthField.currentIndex === index)
                    }
                }
            }
            GlacierRoller {
                id: sendingSecurity
                label: qsTr("Security")
                width: parent.width - Theme.itemSpacingMedium*2
                model: Settings.encryptionModel
                currentIndex: Number(emailAccount.sendSecurity)
                onSelect: function(currentItem) { emailAccount.sendSecurity = currentItem }
                delegate: GlacierRollerItem{
                    Text{
                        height: Theme.itemHeightMedium
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (sendingSecurity.activated && sendingSecurity.currentIndex === index)
                    }
                }
            }
            TextField {
                id: sendUsernameField
                width: parent.width - Theme.itemSpacingMedium*2
                placeholderText: qsTr("Username")
                text: emailAccount.sendUsername
                inputMethodHints: Qt.ImhNoAutoUppercase
                onTextChanged: emailAccount.sendUsername = text
            }
            TextField {
                id: sendPasswordField
                width: parent.width - Theme.itemSpacingMedium*2
                placeholderText: qsTr("Password")
                text: emailAccount.sendPassword
                onTextChanged: emailAccount.sendPassword = text
                echoMode: TextInput.Password
            }
        }
    }


    /* ModalMessageBox {
        id: verifyCancel
        acceptButtonText: qsTr ("Yes")
        cancelButtonText: qsTr ("No")
        title: qsTr ("Discard changes")
        text: qsTr ("You have made changes to your settings, are you sure you want to cancel?")
        onAccepted: {
            settingsPage.state = settingsPage.getHomescreen()
        }
    }*/

    // Like the buttons of the Nemo dialogs
    Item {
        id: buttonBar
        anchors.bottom: parent.bottom
        width: parent.width
        height: Theme.itemHeightLarge + Theme.itemSpacingSmall * 2

        Button {
            objectName: "manualNextButton"
            height: Theme.itemHeightLarge
            width: (parent.width - Theme.itemSpacingSmall * 3) / 2
            anchors.right: parent.right
            anchors.rightMargin: Theme.itemSpacingSmall
            anchors.verticalCenter: parent.verticalCenter
            primary: true

            text: qsTr("Next")
            function validate() {
                var errors = 0;
                if (recvServerField.text.length === 0) {
                    errors++;
                }
                if (recvPortField.text.length === 0) {
                    errors++;
                }
                if (recvUsernameField.text.length === 0) {
                    errors++;
                }
                if (recvPasswordField.text.length === 0) {
                    errors++;
                }
                if (sendServerField.text.length === 0) {
                    errors++;
                }
                if (sendPortField.text.length === 0) {
                    errors++;
                }
                return errors === 0;
            }
            onClicked: {
                if (validate()) {
                    pageStack.push(Qt.resolvedUrl("DetailsScreen.qml"), {emailAccount: emailAccount});
                }
            }
        }
        Button {
            height: Theme.itemHeightLarge
            width: (parent.width - Theme.itemSpacingSmall * 3) / 2
            anchors.left: parent.left
            anchors.leftMargin: Theme.itemSpacingSmall
            anchors.verticalCenter: parent.verticalCenter

            text: qsTr("Cancel")
            onClicked: {
                pageStack.pop(null);
            }
        }
    }
}
