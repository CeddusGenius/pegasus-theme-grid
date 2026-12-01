// Pegasus Frontend
// Copyright (C) 2017  Mátyás Mustoha
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see <http://www.gnu.org/licenses/>.


import QtQuick 2.0


FocusScope {
    id: root

    readonly property bool isLowRes: appWindow.height <= 300

    property int fontSize
    property alias text: textInput.text
    property alias textColor: textInput.color
    property alias placeholder: placeholder.text
    property alias placeholderColor: placeholder.color

    height: root.isLowRes ? 14 : fontSize * 1.7
    clip: true

    Rectangle {
        anchors.fill: parent

        color: "#50000000"
        border.color: "#60000000"
        border.width: root.isLowRes ? 1 : vpx(1)
    }

    TextInput {
        id: textInput

        focus: true

        anchors.fill: parent
        anchors.leftMargin: root.isLowRes ? 4 : vpx(8)
        anchors.rightMargin: root.isLowRes ? 4 : vpx(8)

        verticalAlignment: Text.AlignVCenter
        renderType: root.isLowRes ? Text.NativeRendering : Text.QtRendering

        color: "#eee"
        font {
            pixelSize: root.fontSize
            family: globalFonts.sans
        }
    }

    Text {
        id: placeholder
        anchors.fill: parent
        anchors.leftMargin: root.isLowRes ? 4 : vpx(8)
        anchors.rightMargin: root.isLowRes ? 4 : vpx(8)

        verticalAlignment: Text.AlignVCenter
        renderType: root.isLowRes ? Text.NativeRendering : Text.QtRendering

        color: "#bbb"
        font {
            pixelSize: root.fontSize
            family: globalFonts.sans
            italic: !root.isLowRes
        }

        visible: !textInput.text
    }
}
