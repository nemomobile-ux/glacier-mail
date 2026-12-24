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

QueryDialog {
    id: verifyDelete
    acceptButtonText: qsTr ("Yes")
    rejectButtonText: qsTr ("Cancel")
    titleText: qsTr ("Delete Email")
    message: qsTr ("Are you sure you want to delete this email?")

    onAccepted: { emailAgent.deleteMessage (window.mailId) }
}


