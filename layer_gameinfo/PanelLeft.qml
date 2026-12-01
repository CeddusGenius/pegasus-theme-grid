// Pegasus Frontend
// Copyright (C) 2017-2018  Mátyás Mustoha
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


import QtQuick 2.6
import QtGraphicalEffects 1.0
import "qrc:/qmlutils" as PegasusUtils


Item {
    id: root

    readonly property bool isLowRes: appWindow.height <= 300

    property var game

    signal launchRequested

    onVisibleChanged: {
        if (visible)
            scrollArea.restartScroll();
        else
            scrollArea.stopScroll();
    }


    // description
    PegasusUtils.AutoScroll {
        id: scrollArea
        width: parent.width
        anchors.top: parent.top
        anchors.bottom: playtimes.top

        Text {
            color: "#eee"
            text: (game && game.description) || ""
            width: parent.width
            wrapMode: Text.WordWrap
            horizontalAlignment: root.isLowRes ? Text.AlignLeft : Text.AlignJustify
            renderType: root.isLowRes ? Text.NativeRendering : Text.QtRendering
            font {
                pixelSize: root.isLowRes ? 8 : vpx(16)
                family: globalFonts.sans
            }
        }
    }

    Column {
        id: playtimes
        width: parent.width
        anchors.bottom: actionButtons.top

        topPadding: root.isLowRes ? 6 : labelFontSize * 1.5
        bottomPadding: topPadding
        spacing: root.isLowRes ? 2 : vpx(4)

        readonly property color labelColor: "#4ae";
        readonly property int labelSpacing: root.isLowRes ? 4 : labelFontSize / 2
        readonly property int labelFontSize: root.isLowRes ? 8 : vpx(17)

        Row {
            width: parent.width
            spacing: playtimes.labelSpacing

            Text {
                text: "last played:"
                width: parent.width * 0.5
                color: playtimes.labelColor
                renderType: root.isLowRes ? Text.NativeRendering : Text.QtRendering
                font {
                    pixelSize: playtimes.labelFontSize
                    family: globalFonts.sans
                    capitalization: Font.AllUppercase
                }
                horizontalAlignment: Text.AlignRight
            }

            Text {
                text: {
                    if (!game)
                        return "-";
                    if (isNaN(game.lastPlayed))
                        return "never";

                    var now = new Date();

                    var diffHours = (now.getTime() - game.lastPlayed.getTime()) / 1000 / 60 / 60;
                    if (diffHours < 24 && now.getDate() === game.lastPlayed.getDate())
                        return "today";

                    var diffDays = Math.round(diffHours / 24);
                    if (diffDays <= 1)
                        return "yesterday";

                    return diffDays + " days ago"
                }
                color: "#eee"
                renderType: root.isLowRes ? Text.NativeRendering : Text.QtRendering
                font {
                    pixelSize: playtimes.labelFontSize
                    family: globalFonts.sans
                }
            }
        }

        Row {
            width: parent.width
            spacing: playtimes.labelSpacing

            Text {
                text: "play time:"
                width: parent.width * 0.5
                color: playtimes.labelColor;
                renderType: root.isLowRes ? Text.NativeRendering : Text.QtRendering
                font {
                    pixelSize: playtimes.labelFontSize
                    family: globalFonts.sans
                    capitalization: Font.AllUppercase
                }
                horizontalAlignment: Text.AlignRight
            }

            Text {
                text: {
                    if (!game)
                        return "-";

                    var minutes = Math.ceil(game.playTime / 60)
                    if (minutes <= 90)
                        return Math.round(minutes) + " minutes";

                    return parseFloat((minutes / 60).toFixed(1)) + " hours"
                }
                color: "#eee"
                renderType: root.isLowRes ? Text.NativeRendering : Text.QtRendering
                font {
                    pixelSize: playtimes.labelFontSize
                    family: globalFonts.sans
                }
            }
        }
    }

    Column {
        id: actionButtons
        width: parent.width
        anchors.bottom: parent.bottom
        spacing: root.isLowRes ? 2 : vpx(4)

        GamePanelButton {
            id: toggleFavBtn
            text: root.isLowRes ? "Favorite" : "Toggle favorite on/off" // FIXME: translate

            property bool isFavorite: (game && game.favorite) || false
            function toggleFav() {
                if (game)
                    game.favorite = !game.favorite;
            }

            KeyNavigation.up: launchBtn
            KeyNavigation.down: launchBtn
            Keys.onPressed: {
                if (api.keys.isAccept(event) && !event.isAutoRepeat) {
                    event.accepted = true;
                    toggleFav();
                }
            }
            onClicked: {
                focus = true;
                toggleFav();
            }

            Image {
                id: favHeart
                source: (parent.isFavorite && "../assets/icons/heart_filled.svg") || "../assets/icons/heart_empty.svg"
                sourceSize {
                    width: root.isLowRes ? 16 : 32
                    height: root.isLowRes ? 16 : 32
                }
                asynchronous: true
                fillMode: Image.PreserveAspectFit

                width: root.isLowRes ? 10 : vpx(22)
                height: width
                anchors.left: parent.left
                anchors.leftMargin: root.isLowRes ? 4 : (parent.height - height)
                anchors.verticalCenter: parent.verticalCenter

                visible: false
            }

            ColorOverlay {
                anchors.fill: favHeart
                source: favHeart
                color: parent.focus ? "#eee" : "#666"
            }
        }
        GamePanelButton {
            id: launchBtn
            text: "Launch"
            lineHeight: root.isLowRes ? 1.8 : 2.5

            focus: true
            Keys.onPressed: {
                if (api.keys.isAccept(event) && !event.isAutoRepeat) {
                    event.accepted = true;
                    launchRequested();
                }
            }
            onClicked: {
                focus = true;
                launchRequested();
            }
        }
    }
}
