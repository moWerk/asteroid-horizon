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
import QtSensors 5.2
import QtMultimedia 5.6
import Sailfish.Silica 1.0
import org.nemomobile.systemsettings 1.0
import Nemo.KeepAlive 1.2

Page {
    id: root

    allowedOrientations: Orientation.Portrait

    // The scale is a drawing, so its geometry follows the screen width;
    // text and controls use the theme sizes.
    readonly property real unit: width / 100
    readonly property real lineWidth: Math.max(1, Math.round(unit * 0.3))
    // over the camera picture the theme colours would not read
    readonly property color ink: horizonMode ? "white" : Theme.primaryColor

    // --- Sensor smoothing ---
    property real smoothedX: 0
    property real smoothedY: 0
    property real smoothedZ: 1
    property real smoothingFactor: 0.14

    // --- Derived angles (degrees) ---
    // pitch: tilt top-edge down (away from user). Positive = top edge dips.
    // roll:  tilt left-right. Positive = left edge dips.
    property real pitch: Math.atan2(-smoothedY, Math.abs(smoothedZ)) * 180 / Math.PI
    property real roll:  Math.atan2( smoothedX, Math.abs(smoothedZ)) * 180 / Math.PI

    // --- User zero / delta mode ---
    property bool userZero:   false
    property real zeroPitch:  0
    property real zeroRoll:   0
    property real dispPitch: frozen ? frozenPitch : (userZero ? pitch - zeroPitch : pitch)
    property real dispRoll:  frozen ? frozenRoll  : (userZero ? roll  - zeroRoll  : roll)
    property real dispPitchLabel: dispPitch
    property real dispRollLabel:  dispRoll

    // --- Freeze mode ---
    property bool frozen:       false
    property real frozenPitch:  0
    property real frozenRoll:   0

    // --- Label update timer — decouples text refresh from sensor rate ---
    Timer {
        id: labelUpdateTimer
        interval: 250
        repeat: true
        running: !root.frozen && accel.active
        onTriggered: {
            root.dispPitchLabel = root.dispPitch
            root.dispRollLabel  = root.dispRoll
            app.roll  = root.dispRoll
            app.pitch = root.dispPitch
        }
    }

    // --- Horizon mode (auto, blocked by userZero) ---
    // Enter: tilted more than 60° towards or away from the user.
    // Exit: back within 20° of lying flat. The angle from flat counts any
    // direction, so rolling the upright phone sideways does not end the
    // mode; the forward tilt alone dropped out at about 75° of roll. In a
    // recording on the C2 (author, 2026-10-17) the angle from flat stayed
    // between 66° and 89° while horizon mode was in use.
    property bool horizonMode: false
    property real horizonRoll: Math.atan2(smoothedX, smoothedY) * 180 / Math.PI
    property real tiltFromFlat: Math.atan2(Math.sqrt(smoothedX * smoothedX + smoothedY * smoothedY),
                                           Math.abs(smoothedZ)) * 180 / Math.PI

    onPitchChanged: {
        if (userZero) return
        if (!horizonMode && Math.abs(pitch) > 60 && axisLock === 0 && !frozen) horizonMode = true
    }
    onTiltFromFlatChanged: if (horizonMode && tiltFromFlat < 20) horizonMode = false

    // --- Axis snap-lock: 0=none, 1=X (dot moves only horizontally), 2=Y (dot moves only vertically) ---
    property int axisLock: 0

    // --- Scale geometry ---
    // scaleRange is the half-axis range in degrees (e.g. 20 = ±20°)
    // Animated on change so ticks and dot position transition smoothly.
    readonly property var ranges: [5, 10, 15, 20, 30]
    property int  rangeIndex: 4
    property real scaleRange: ranges[rangeIndex]
    Behavior on scaleRange { NumberAnimation { duration: 350; easing.type: Easing.InOutQuad } }

    property int  tickCount: {
        if (scaleRange <= 5)  return 5   // 1° steps
        if (scaleRange <= 10) return 5   // 2° steps
        if (scaleRange <= 15) return 3   // 5° steps
        if (scaleRange <= 20) return 4   // 5° steps
        return 6                          // 5° steps, ±30°
    }
    property real tickStep: {
        if (scaleRange <= 5)  return 1
        if (scaleRange <= 10) return 2
        return 5
    }
    property real scaleHalfWidth: unit * 32
    property real tickMajorLen:   unit * 4
    property real tickMinorLen:   unit * 2.5

    // pixels per degree on the scale
    property real pxPerDeg: scaleHalfWidth / scaleRange

    // --- Dot target position (clamped to scale bounds) ---
    property real dotTargetX: {
        var v = axisLock === 2 ? 0 : Math.max(-scaleRange, Math.min(scaleRange, dispRoll))
        return width  / 2 + v * pxPerDeg
    }
    property real dotTargetY: {
        var v = axisLock === 1 ? 0 : Math.max(-scaleRange, Math.min(scaleRange, dispPitch))
        return height / 2 + v * pxPerDeg
    }

    // --- Accelerometer ---
    // runs while the app or its cover is on screen
    Accelerometer {
        id: accel
        active: Qt.application.active || app.coverActive
        dataRate: 30
        onReadingChanged: {
            root.smoothedX = root.smoothedX + root.smoothingFactor * (reading.x - root.smoothedX)
            root.smoothedY = root.smoothedY + root.smoothingFactor * (reading.y - root.smoothedY)
            root.smoothedZ = root.smoothedZ + root.smoothingFactor * (reading.z - root.smoothedZ)
        }
    }

    // --- Display: full brightness while the app runs, restored when it closes ---
    property int startBrightness: -1

    DisplayBlanking { preventBlanking: Qt.application.active }

    Component.onDestruction: {
        if (startBrightness !== -1)
            displaySettings.brightness = startBrightness
    }

    DisplaySettings {
        id: displaySettings
        onBrightnessChanged: {
            if (root.startBrightness !== -1) return
            root.startBrightness = brightness
            brightness = maximumBrightness
        }
    }

    // =========================================================
    // Camera — the background in horizon mode
    // =========================================================
    // In horizon mode (phone held upright, tilted more than 60° towards the
    // user) the back camera's viewfinder replaces the ambience. The camera
    // keeps running while the app is in front and is only hidden, so
    // switching is a 120 ms fade, not a camera start.
    Camera {
        id: cam
        position: Camera.BackFace
        captureMode: Camera.CaptureViewfinder
        // released in the background, so other apps get the camera and the
        // cover does not keep it busy; the one slow start is on returning
        cameraState: Qt.application.active ? Camera.ActiveState : Camera.UnloadedState
        onCameraStatusChanged: console.log("HORIZON camera status " + cameraStatus
                                           + " orientation " + orientation)
        onErrorStringChanged: if (errorString !== "") console.log("HORIZON camera error: " + errorString)
    }

    Item {
        id: cameraLayer
        anchors.fill: parent
        opacity: root.horizonMode ? 1.0 : 0.0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 120 } }

        VideoOutput {
            anchors.fill: parent
            source: cam
            fillMode: VideoOutput.PreserveAspectCrop
            // No rotation, as in the stock camera app (jolla-camera's camera.qml:
            // a VideoOutput in the native portrait window with only source set;
            // camera.orientation, 270 on the C2, is used there for focus areas
            // only). autoOrientation would follow the screen orientation, which
            // the horizon mode's roll would flip at 45°. Upright picture
            // confirmed by the author on his C2.
            orientation: 0
        }

        // a light scrim keeps the white scale readable over a bright picture
        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: 0.25
        }
    }

    // =========================================================
    // Scale root — rotates in horizon mode to stay level
    // =========================================================
    Item {
        id: scaleRoot
        anchors.centerIn: parent
        width:  parent.width
        height: parent.height

        rotation: horizonMode ? horizonRoll : 0

        Behavior on rotation {
            SmoothedAnimation { velocity: 120; duration: 300 }
        }

        // --- X axis line ---
        Rectangle {
            anchors.centerIn: parent
            width:  scaleHalfWidth * 2
            height: root.lineWidth
            color:  root.ink
            opacity: 0.35
        }

        // --- Y axis line ---
        Rectangle {
            anchors.centerIn: parent
            width:  root.lineWidth
            height: scaleHalfWidth * 2
            color:  root.ink
            opacity: 0.35
        }

        // --- Center cross mark ---
        Rectangle {
            anchors.centerIn: parent
            width:  unit * 2
            height: root.lineWidth
            color:  root.ink
            opacity: 0.6
        }
        Rectangle {
            anchors.centerIn: parent
            width:  root.lineWidth
            height: unit * 2
            color:  root.ink
            opacity: 0.6
        }

        // --- X axis tick marks (both sides) ---
        Repeater {
            model: tickCount * 2   // negative and positive side
            delegate: Rectangle {
                property int idx:    index < tickCount ? -(tickCount - index) : (index - tickCount + 1)
                property real degVal: idx * tickStep
                property bool isMajor: Math.abs(idx) % 2 === 0

                x: parent.width  / 2 + degVal * pxPerDeg - width  / 2
                y: parent.height / 2 - height / 2
                width:  root.lineWidth
                height: isMajor ? tickMajorLen : tickMinorLen
                color:  root.ink
                opacity: 0.45
            }
        }

        // --- Y axis tick marks (both sides) ---
        Repeater {
            model: tickCount * 2
            delegate: Rectangle {
                property int idx:    index < tickCount ? -(tickCount - index) : (index - tickCount + 1)
                property real degVal: idx * tickStep
                property bool isMajor: Math.abs(idx) % 2 === 0

                x: parent.width  / 2 - width  / 2
                y: parent.height / 2 + degVal * pxPerDeg - height / 2
                width:  isMajor ? tickMajorLen : tickMinorLen
                height: root.lineWidth
                color:  root.ink
                opacity: 0.45
            }
        }

        // --- X degree label (left end of X axis) ---
        Label {
            visible: !horizonMode
            x: parent.width / 2 - scaleHalfWidth - Theme.paddingLarge * 2 - height
            y: parent.height / 2 + width / 2
            rotation: -90
            transformOrigin: Item.TopLeft
            text: dispRollLabel.toFixed(1) + "°"
            font.pixelSize: Theme.fontSizeExtraLarge
            color: Theme.primaryColor
            opacity: axisLock !== 0 ? 0.4 : 1.0
            Behavior on opacity { FadeAnimation { duration: 150 } }
        }

        // --- X lock (right end of X axis) ---
        IconButton {
            visible: !horizonMode
            anchors.verticalCenter: parent.verticalCenter
            x: parent.width / 2 + scaleHalfWidth + Theme.paddingLarge
            icon.source: "image://theme/icon-m-device-lock"
            highlighted: down || axisLock === 1
            opacity: axisLock === 2 ? 0.4 : 1.0
            onClicked: axisLock = (axisLock === 1) ? 0 : 1
        }

        // --- Y degree label (top end of Y axis) ---
        Label {
            id: yAxisLabel
            visible: !horizonMode
            x: parent.width  / 2 - width / 2
            y: parent.height / 2 - scaleHalfWidth - height - Theme.paddingLarge * 2
            text: dispPitchLabel.toFixed(1) + "°"
            font.pixelSize: Theme.fontSizeExtraLarge
            color: Theme.primaryColor
            opacity: axisLock !== 0 ? 0.4 : 1.0
            Behavior on opacity { FadeAnimation { duration: 150 } }
        }

        // --- Y lock (bottom end of Y axis) ---
        IconButton {
            id: yLock
            visible: !horizonMode
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height / 2 + scaleHalfWidth + Theme.paddingLarge
            icon.source: "image://theme/icon-m-device-lock"
            highlighted: down || axisLock === 2
            opacity: axisLock === 1 ? 0.4 : 1.0
            onClicked: axisLock = (axisLock === 2) ? 0 : 2
        }
    }

    // =========================================================
    // Indicator dot — hidden in horizon mode
    // =========================================================
    Rectangle {
        id: dot
        width:  unit * 5
        height: unit * 5
        radius: width / 2
        color:  userZero ? Theme.highlightColor : Theme.primaryColor
        visible: !horizonMode
        rotation: axisLock === 2 ? -90 : 0
        Behavior on rotation { NumberAnimation { duration: 150 } }

        x: dotTargetX - width  / 2
        y: dotTargetY - height / 2

        Behavior on x {
            SmoothedAnimation { velocity: unit * 160; duration: 80 }
        }
        Behavior on y {
            SmoothedAnimation { velocity: unit * 200; duration: 80 }
        }
        Behavior on color {
            ColorAnimation { duration: 150 }
        }

        // --- Crosshair lines ---
        Rectangle {
            anchors.centerIn: parent
            width:  parent.width + unit * 5
            height: root.lineWidth * 2
            color:  parent.color
        }
        Rectangle {
            anchors.centerIn: parent
            width:  root.lineWidth * 2
            height: parent.height + unit * 5
            color:  parent.color
        }

        // --- Dot value label (visible when axis is locked) ---
        Label {
            visible: axisLock !== 0
            anchors {
                horizontalCenter: parent.horizontalCenter
                top: parent.bottom
                topMargin: Theme.paddingMedium
            }
            text: {
                if      (axisLock === 1) return dispRollLabel.toFixed(1)  + "°"
                else if (axisLock === 2) return dispPitchLabel.toFixed(1) + "°"
                return ""
            }
            font.pixelSize: Theme.fontSizeHuge
            color: Theme.highlightColor
        }

        // --- Tap to toggle user zero ---
        MouseArea {
            anchors.fill: parent
            anchors.margins: -Theme.paddingLarge
            onClicked: {
                if (!userZero) {
                    zeroPitch = pitch
                    zeroRoll  = roll
                    userZero  = true
                } else {
                    userZero  = false
                    zeroPitch = 0
                    zeroRoll  = 0
                }
            }
        }
    }

    // =========================================================
    // Horizon mode horizon line indicator
    // =========================================================
    Item {
        anchors.centerIn: parent
        visible: horizonMode

        // Horizon line — stays horizontal, represents the true horizon
        Rectangle {
            anchors.centerIn: parent
            width:  unit * 50
            height: root.lineWidth * 2
            color:  Theme.highlightColor
        }

        // Roll angle label in horizon mode, below the turning scale
        Label {
            anchors {
                horizontalCenter: parent.horizontalCenter
                top: parent.bottom
                topMargin: scaleHalfWidth + Theme.paddingLarge * 2
            }
            text: dispRollLabel.toFixed(1) + "°"
            font.pixelSize: Theme.fontSizeHuge
            color: "white"
        }
    }

    PageHeader {
        id: header
        title: horizonMode ? "Horizon" : "Scale"
    }

    // A hint how to switch between the two modes
    Label {
        id: modeHint
        anchors {
            bottom: parent.bottom
            bottomMargin: Theme.paddingLarge * 2
            horizontalCenter: parent.horizontalCenter
        }
        text: horizonMode ? "Lay down flat for Scale Mode" : "Tilt towards you for Horizon View"
        color: horizonMode ? "white" : Theme.secondaryColor
        opacity: horizonMode ? 0.7 : 1.0
        font.pixelSize: Theme.fontSizeSmall
    }

    // =========================================================
    // Freeze — the whole area above the scale
    // =========================================================
    BackgroundItem {
        id: freezeArea
        visible: !horizonMode
        x: Theme.paddingLarge * 2
        y: header.height + Theme.paddingLarge
        width: parent.width - 4 * Theme.paddingLarge
        height: yAxisLabel.y - Theme.paddingLarge * 2 - y
        onClicked: {
            if (!frozen) {
                frozenPitch = dispPitch
                frozenRoll  = dispRoll
                frozen      = true
            } else {
                frozen = false
            }
        }

        Label {
            anchors.centerIn: parent
            text: "Freeze"
            color: frozen || freezeArea.highlighted ? Theme.highlightColor : Theme.primaryColor
            font.pixelSize: Theme.fontSizeHuge
        }
    }

    // =========================================================
    // Range — the whole area below the scale, a tap steps to the next range
    // =========================================================
    BackgroundItem {
        id: rangeArea
        visible: !horizonMode
        x: Theme.paddingLarge * 2
        y: yLock.y + yLock.height + Theme.paddingLarge * 2
        width: parent.width - 4 * Theme.paddingLarge
        height: modeHint.y - Theme.paddingLarge * 2 - y
        onClicked: root.rangeIndex = (root.rangeIndex + 1) % root.ranges.length

        Column {
            anchors.centerIn: parent

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Range"
                color: rangeArea.highlighted ? Theme.secondaryHighlightColor : Theme.secondaryColor
                font.pixelSize: Theme.fontSizeMedium
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "±" + root.ranges[root.rangeIndex] + "°"
                color: rangeArea.highlighted ? Theme.highlightColor : Theme.primaryColor
                font.pixelSize: Theme.fontSizeHuge
            }
        }
    }
}
