/* Copyright (C) 2018 Chupligin Sergey <neochapay@gmail.com>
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

Column {
    id: background

    property alias model: repeater.model
    property alias text: input.text

    // Adds the addresses of the field, separated by commas, semicolons or spaces
    function complete () {
        const addresses = text.split(/[,; ]+/);
        for (let i = 0; i < addresses.length; i++) {
            if (addresses[i] !== "") {
                background.model.append({name: "", email: addresses[i]});
            }
        }
        text = "";
    }

    Flow {
        width: parent.width
        spacing: Theme.itemSpacingMedium

        Repeater {
            id: repeater
            EmailAddress {
                height: Theme.itemHeightSmall
                emailAddress: email
                givenName: name
                onClicked: repeater.model.remove(index)
            }
        }
    }

    TextField {
        id: input
        objectName: "recipientField"
        width: parent.width
        placeholderText: qsTr("To:")
        inputMethodHints: Qt.ImhEmailCharactersOnly | Qt.ImhNoAutoUppercase
        Keys.onReturnPressed: background.complete()
        onTextChanged: {
            if (/[,; ]$/.test(text)) {
                background.complete();
            }
        }
    }
}
