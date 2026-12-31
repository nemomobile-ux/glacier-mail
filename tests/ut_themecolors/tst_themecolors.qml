// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: Apache-2.0

import QtQuick
import QtTest

import Nemo

import "../../src/qml"

// Theme icons are white files and the theme may be light: icons ask for the text color of the theme
Item {
    id: root
    width: 400
    height: 800

    AttachmentPill {
        id: pill
        uri: "file:///tmp/report.pdf"
    }

    TestCase {
        name: "ThemeColors"
        when: windowShown

        function findItem(item, test) {
            if (test(item)) {
                return item
            }
            for (let i = 0; i < item.children.length; i++) {
                const found = findItem(item.children[i], test)
                if (found) {
                    return found
                }
            }
            return null
        }

        function test_attachmentIcon() {
            const icon = findItem(pill, function(item) { return item.source !== undefined })
            compare(icon.source.toString(), "image://theme/file-o?" + Theme.textColor)
        }
    }
}
