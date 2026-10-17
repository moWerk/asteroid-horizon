/*
 * Copyright (C) 2026 - Timo Könnecke <github.com/moWerk>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.6
import Sailfish.Silica 1.0
import "pages"

ApplicationWindow {
    id: app

    // last shown angles, for the cover
    property real roll:  0
    property real pitch: 0
    property bool coverActive: false

    allowedOrientations: Orientation.Portrait

    initialPage: Component { LevelPage { } }

    cover: Component {
        CoverBackground {
            onStatusChanged: app.coverActive = status === Cover.Active

            Column {
                anchors.centerIn: parent
                spacing: Theme.paddingMedium

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "↔ " + app.roll.toFixed(1) + "°"
                    color: Theme.highlightColor
                    font.pixelSize: Theme.fontSizeLarge
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "↕ " + app.pitch.toFixed(1) + "°"
                    color: Theme.highlightColor
                    font.pixelSize: Theme.fontSizeLarge
                }
            }

            Label {
                anchors {
                    bottom: parent.bottom
                    bottomMargin: Theme.paddingLarge
                    horizontalCenter: parent.horizontalCenter
                }
                text: "Horizon"
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }
}
