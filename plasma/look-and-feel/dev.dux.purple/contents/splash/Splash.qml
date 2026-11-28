/*
    Dux Purple splash screen — Material You dark
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    color: "#141218"

    property int stage

    onStageChanged: {
        if (stage === 2) {
            introAnimation.running = true;
        } else if (stage === 5) {
            busyFade.running = true;
        }
    }

    Image {
        anchors.fill: parent
        source: "images/glow.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Column {
            anchors.centerIn: parent
            spacing: Kirigami.Units.gridUnit * 1.5

            Image {
                id: logo
                readonly property real size: Kirigami.Units.gridUnit * 8
                anchors.horizontalCenter: parent.horizontalCenter
                asynchronous: true
                source: "images/dux.svg"
                sourceSize.width: size
                sourceSize.height: size
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Dux Purple"
                color: "#E6E0E9"
                font.pixelSize: Kirigami.Units.gridUnit * 0.85
                font.letterSpacing: Kirigami.Units.gridUnit * 0.22
                font.weight: Font.Medium
            }
        }

        Image {
            id: busyIndicator
            y: parent.height - (parent.height - logo.y) / 2 - height / 2
            anchors.horizontalCenter: parent.horizontalCenter
            asynchronous: true
            source: "images/busy.svg"
            sourceSize.height: Kirigami.Units.gridUnit * 2
            sourceSize.width: Kirigami.Units.gridUnit * 2
            RotationAnimator on rotation {
                from: 0
                to: 360
                duration: 2200
                loops: Animation.Infinite
                running: Kirigami.Units.longDuration > 1
            }
        }
    }

    OpacityAnimator {
        id: introAnimation
        running: false
        target: content
        from: 0
        to: 1
        duration: Kirigami.Units.veryLongDuration * 2
        easing.type: Easing.InOutQuad
    }

    NumberAnimation {
        id: busyFade
        running: false
        target: busyIndicator
        property: "opacity"
        from: 1
        to: 0
        duration: Kirigami.Units.longDuration
    }
}
