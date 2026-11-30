/*
    Dux Purple — SDDM greeter
    Material You dark, built from the Dux Shell "Purple" palette.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.15
import SddmComponents 2.0

Item {
    id: root
    implicitWidth: 1600
    implicitHeight: 900

    // ---- palette: theme.conf values, with on-palette defaults ---------
    readonly property color cSurface:           config.surface            ? config.surface            : "#141218"
    readonly property color cSurfaceLow:        config.surfaceLow         ? config.surfaceLow         : "#1D1B20"
    readonly property color cSurfaceContainer:  config.surfaceContainer   ? config.surfaceContainer   : "#211F24"
    readonly property color cSurfaceHigh:       config.surfaceHigh        ? config.surfaceHigh        : "#2B292F"
    readonly property color cOnSurface:         config.onSurface          ? config.onSurface          : "#E6E0E9"
    readonly property color cOnSurfaceVariant:  config.onSurfaceVariant   ? config.onSurfaceVariant   : "#CAC4CF"
    readonly property color cOutline:           config.outline            ? config.outline            : "#948F99"
    readonly property color cOutlineVariant:    config.outlineVariant     ? config.outlineVariant     : "#49454E"
    readonly property color cPrimary:           config.primary            ? config.primary            : "#D0BCFF"
    readonly property color cOnPrimary:         config.onPrimary          ? config.onPrimary          : "#381E72"
    readonly property color cPrimaryContainer:  config.primaryContainer   ? config.primaryContainer   : "#4F378B"
    readonly property color cOnPrimaryContainer:config.onPrimaryContainer ? config.onPrimaryContainer : "#EADDFF"
    readonly property color cError:             config.error              ? config.error              : "#F2B8B5"
    readonly property color cPositive:          config.positive           ? config.positive           : "#81C995"
    readonly property color cWarning:           config.warning            ? config.warning            : "#FFB74D"

    readonly property color cPrimaryHover: "#E1D2FF"

    readonly property bool showClock:   config.showClock   !== "false"
    readonly property bool showAvatars: config.showAvatars !== "false"
    readonly property bool showPower:   config.showPower   !== "false"
    readonly property real cardOpacity: config.cardOpacity ? Number(config.cardOpacity) : 0.92
    // Wallpaper blur is runtime-toggled; false keeps the crisp image.
    readonly property bool blurBackground: config.blurBackground !== "false"
    readonly property real blurRadius: config.backgroundBlur ? Number(config.backgroundBlur) : 14

    // 1600x900 reference canvas; keep the composition intact on any screen.
    readonly property real uiScale: Math.max(0.72, Math.min(width / 1600, height / 900, 1.35))
    function px(v) { return Math.round(v * uiScale) }

    property date now: new Date()
    property bool busy: false
    property string notice: ""
    property bool noticeError: false
    property bool revealPassword: false
    property int selectedUser: 0
    property int selectedSession: typeof sessionIndex !== "undefined" ? sessionIndex : 0
    property bool sessionMenuOpen: false

    readonly property bool avatarMode: false
    property string loginName: ""
    property string sessionName: "Plasma"
    readonly property string activeLogin: avatarMode ? loginName : (userField.text || "")

    // SDDM's models are QAbstractListModels without get(): read their
    // roles from lightweight hidden delegates instead.
    Repeater {
        id: userProbe
        model: typeof userModel !== "undefined" ? userModel : 0
        delegate: Item {
            width: 0; height: 0; visible: false
            property string userName: model.name || ""
        }
    }
    Repeater {
        id: sessionProbe
        model: typeof sessionModel !== "undefined" ? sessionModel : 0
        delegate: Item {
            width: 0; height: 0; visible: false
            property string sessionLabel: model.name || ""
        }
    }

    function syncUser() {
        var item = selectedUser >= 0 && selectedUser < userProbe.count
                   ? userProbe.itemAt(selectedUser) : null
        loginName = item && item.userName ? item.userName : ""
    }

    function syncSession() {
        var item = selectedSession >= 0 && selectedSession < sessionProbe.count
                   ? sessionProbe.itemAt(selectedSession) : null
        sessionName = item && item.sessionLabel ? item.sessionLabel : "Plasma"
    }

    onSelectedUserChanged: {
        passwordField.text = ""
        notice = ""
        syncUser()
    }
    onSelectedSessionChanged: syncSession()

    TextConstants { id: strings }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: now = new Date()
    }

    // Start on the last user SDDM remembered (when there is one).
    Component.onCompleted: {
        if (typeof userModel !== "undefined" && userModel.lastIndex >= 0)
            selectedUser = Math.min(userModel.lastIndex, userModel.count - 1)
        Qt.callLater(syncUser)
        Qt.callLater(syncSession)
    }

    // Give the greeter window a moment to accept focus before typing.
    Timer {
        interval: 250
        running: true
        onTriggered: passwordField.forceActiveFocus()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            busy = false
            noticeError = true
            notice = strings.loginFailed
            passwordField.text = ""
            rejectAnimation.start()
            passwordField.forceActiveFocus()
        }
        function onLoginSucceeded() {
            busy = false
            noticeError = false
            notice = strings.loginSucceeded
        }
        function onInformationMessage(message) {
            busy = false
            noticeError = true
            notice = message
        }
    }

    function attemptLogin() {
        if (busy) return
        if (!activeLogin) {
            noticeError = true
            notice = strings.promptUser
            return
        }
        notice = ""
        busy = true
        sddm.login(activeLogin, passwordField.text, selectedSession)
    }

    // ---- wallpaper + scrim --------------------------------------------
    Image {
        id: wallpaperImage
        anchors.fill: parent
        source: config.background ? config.background : "background.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        onStatusChanged: {
            if (status === Image.Ready && wallpaperTexture) wallpaperTexture.scheduleUpdate()
        }
    }

    // Optional runtime blur: one static pass over the wallpaper texture.
    ShaderEffectSource {
        id: wallpaperTexture
        sourceItem: wallpaperImage
        live: false  // the wallpaper never changes after it loads
        visible: false
    }
    ShaderEffect {
        visible: blurBackground
        anchors.fill: parent
        property var source: wallpaperTexture
        property real stepX: px(blurRadius) / Math.max(root.width, 1)
        property real stepY: px(blurRadius) / Math.max(root.height, 1)
        fragmentShader: "
            varying vec2 qt_TexCoord0;
            uniform sampler2D source;
            uniform float stepX;
            uniform float stepY;
            uniform float qt_Opacity;
            void main() {
                vec2 p = qt_TexCoord0;
                vec2 sx = vec2(stepX, 0.0);
                vec2 sy = vec2(0.0, stepY);
                vec4 c = texture2D(source, p) * 0.20;
                c += texture2D(source, p + sx) * 0.10;
                c += texture2D(source, p - sx) * 0.10;
                c += texture2D(source, p + sy) * 0.10;
                c += texture2D(source, p - sy) * 0.10;
                c += texture2D(source, p + sx + sy) * 0.075;
                c += texture2D(source, p - sx + sy) * 0.075;
                c += texture2D(source, p + sx - sy) * 0.075;
                c += texture2D(source, p - sx - sy) * 0.075;
                c += texture2D(source, p + sx * 2.0) * 0.025;
                c += texture2D(source, p - sx * 2.0) * 0.025;
                c += texture2D(source, p + sy * 2.0) * 0.025;
                c += texture2D(source, p - sy * 2.0) * 0.025;
                gl_FragColor = c * qt_Opacity;
            }
        "
    }

    Rectangle {
        anchors.fill: parent
        color: cSurface
        opacity: 0.22
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(cSurface.r, cSurface.g, cSurface.b, 0.62) }
            GradientStop { position: 0.42; color: Qt.rgba(cSurface.r, cSurface.g, cSurface.b, 0.06) }
            GradientStop { position: 1.0; color: Qt.rgba(cSurface.r, cSurface.g, cSurface.b, 0.66) }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            sessionMenuOpen = false
            passwordField.forceActiveFocus()
        }
        z: 1
    }

    // Soft Material glow under the card.
    Image {
        anchors.centerIn: card
        width: px(900); height: px(700)
        source: "halo.png"
        asynchronous: true
        z: 2
    }

    // ---- clock ---------------------------------------------------------
    Item {
        id: clock
        visible: showClock
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: px(32)
        width: Math.min(root.width - px(128), px(460))
        height: timeText.height + dateText.height + hostText.height + px(4)
        z: 2
        // Hidden source for the blurred time glyphs.
        Text {
            id: timeSource
            visible: false
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: timeText.text
            color: cOnSurface
            font.pixelSize: px(76)
            font.weight: Font.Bold
            font.letterSpacing: px(-1)
        }
        ShaderEffectSource {
            id: timeTexture
            sourceItem: timeSource
            visible: false
        }
        ShaderEffect {
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: timeSource.width
            height: timeSource.height
            property var source: timeTexture
            property real blurStep: px(1.2)
            fragmentShader: "
                varying vec2 qt_TexCoord0;
                uniform sampler2D source;
                uniform float blurStep;
                uniform float qt_Opacity;
                void main() {
                    vec4 c = texture2D(source, qt_TexCoord0) * 0.28;
                    c += texture2D(source, qt_TexCoord0 + vec2(blurStep, 0.0)) * 0.12;
                    c += texture2D(source, qt_TexCoord0 - vec2(blurStep, 0.0)) * 0.12;
                    c += texture2D(source, qt_TexCoord0 + vec2(0.0, blurStep)) * 0.12;
                    c += texture2D(source, qt_TexCoord0 - vec2(0.0, blurStep)) * 0.12;
                    c += texture2D(source, qt_TexCoord0 + vec2(blurStep, blurStep)) * 0.06;
                    c += texture2D(source, qt_TexCoord0 - vec2(blurStep, blurStep)) * 0.06;
                    c += texture2D(source, qt_TexCoord0 + vec2(blurStep, -blurStep)) * 0.06;
                    c += texture2D(source, qt_TexCoord0 + vec2(-blurStep, blurStep)) * 0.06;
                    gl_FragColor = c * qt_Opacity;
                }
            "
        }
        Text {
            id: timeShadow
            anchors.top: parent.top
            anchors.topMargin: px(2)
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: timeText.text
            color: Qt.rgba(0, 0, 0, 0.32)
            font.pixelSize: px(76)
            font.weight: Font.Bold
            font.letterSpacing: px(-1)
        }
        Text {
            id: timeText
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatTime(now, config.timeFormat ? config.timeFormat : "hh:mm")
            color: cOnSurface
            opacity: 0.45
            font.pixelSize: px(76)
            font.weight: Font.Bold
            font.letterSpacing: px(-1)
        }
        Text {
            id: dateText
            anchors.top: timeText.bottom
            anchors.topMargin: px(2)
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: Qt.formatDate(now, Qt.DefaultLocaleLongDate)
            color: cOnSurfaceVariant
            font.pixelSize: px(15)
        }
        Text {
            id: hostText
            anchors.top: dateText.bottom
            anchors.topMargin: px(2)
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: typeof sddm !== "undefined" && sddm.hostName ? sddm.hostName.toUpperCase() : ""
            color: cPrimary
            opacity: 0.85
            font.pixelSize: px(10)
            font.letterSpacing: px(3)
        }
    }

    // ---- login card ----------------------------------------------------
    Item {
        id: card
        width: px(456)
        height: cardColumn.implicitHeight + px(56)
        anchors.centerIn: parent
        z: 3

        transform: Translate { id: cardShake; x: 0 }

        Rectangle {
            anchors.fill: parent
            radius: px(28)
            color: cSurfaceContainer
            opacity: cardOpacity
            border.color: cOutlineVariant
            border.width: 1
        }
        Rectangle {
            anchors.top: parent.top
            anchors.topMargin: px(2)
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - px(80)
            height: px(3)
            radius: px(2)
            color: cPrimary
            opacity: 0.6
        }

        SequentialAnimation {
            id: rejectAnimation
            NumberAnimation { target: cardShake; property: "x"; from: 0; to: px(-7); duration: 55 }
            NumberAnimation { target: cardShake; property: "x"; to: px(7); duration: 110 }
            NumberAnimation { target: cardShake; property: "x"; to: 0; duration: 55 }
        }

        Column {
            id: cardColumn
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: px(28)
            anchors.leftMargin: px(32)
            anchors.rightMargin: px(32)
            spacing: px(18)

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Welcome back"
                color: cOnSurface
                font.pixelSize: px(26)
                font.weight: Font.Medium
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Enter your password to continue"
                color: cOnSurfaceVariant
                font.pixelSize: px(13)
            }

            // Username field (avatar picker removed).
            Item {
                width: parent.width
                height: px(56)
                visible: !avatarMode
                Rectangle {
                    anchors.fill: parent
                    radius: px(16)
                    color: cSurfaceHigh
                    border.color: userField.activeFocus ? cPrimary : cOutlineVariant
                    border.width: userField.activeFocus ? 2 : 1
                }
                TextInput {
                    id: userField
                    anchors.fill: parent
                    anchors.margins: px(18)
                    verticalAlignment: TextInput.AlignVCenter
                    color: cOnSurface
                    font.pixelSize: px(15)
                    onAccepted: passwordField.forceActiveFocus()
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: px(18)
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !userField.text && !userField.activeFocus
                    text: strings.userName
                    color: cOnSurfaceVariant
                    opacity: 0.75
                    font.pixelSize: px(15)
                }
            }

            // Password.
            Item {
                width: parent.width
                height: px(56)
                Rectangle {
                    anchors.fill: parent
                    radius: px(16)
                    color: cSurfaceHigh
                    border.color: passwordField.activeFocus ? cPrimary : cOutlineVariant
                    border.width: passwordField.activeFocus ? 2 : 1
                    Behavior on border.color { ColorAnimation { duration: 160 } }
                }
                TextInput {
                    id: passwordField
                    anchors.fill: parent
                    anchors.leftMargin: px(18)
                    anchors.rightMargin: px(54)
                    verticalAlignment: TextInput.AlignVCenter
                    color: cOnSurface
                    font.pixelSize: px(16)
                    echoMode: revealPassword ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "\u25cf"
                    focus: true
                    onAccepted: attemptLogin()
                    onTextChanged: {
                        if (noticeError) { notice = ""; noticeError = false }
                    }
                    Keys.onPressed: {
                        if (event.key === Qt.Key_Escape) {
                            sessionMenuOpen = false
                            event.accepted = true
                        }
                    }
                }
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: px(18)
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !passwordField.text && !passwordField.activeFocus
                    text: strings.password
                    color: cOnSurfaceVariant
                    opacity: 0.75
                    font.pixelSize: px(15)
                }
                Item {
                    anchors.right: parent.right
                    anchors.rightMargin: px(12)
                    anchors.verticalCenter: parent.verticalCenter
                    width: px(32); height: px(32)
                    Image {
                        anchors.centerIn: parent
                        width: px(18); height: px(18)
                        fillMode: Image.PreserveAspectFit
                        source: revealPassword ? "icons/eye-off.svg" : "icons/eye.svg"
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            revealPassword = !revealPassword
                            passwordField.forceActiveFocus()
                        }
                    }
                }
            }

            // Caps Lock hint.
            Item {
                width: parent.width
                height: visible ? px(20) : 0
                visible: typeof keyboard !== "undefined" && keyboard.capsLock
                Row {
                    anchors.centerIn: parent
                    spacing: px(6)
                    Image {
                        width: px(14); height: px(14)
                        source: "icons/warning.svg"
                    }
                    Text {
                        text: strings.capslockWarning
                        color: cWarning
                        font.pixelSize: px(11)
                    }
                }
            }

            // Sign in.
            Rectangle {
                width: parent.width
                height: px(56)
                radius: px(16)
                color: loginArea.containsMouse && !busy ? cPrimaryHover : cPrimary
                opacity: busy ? 0.7 : 1
                Behavior on color { ColorAnimation { duration: 150 } }
                Text {
                    anchors.centerIn: parent
                    text: busy ? "Signing in…" : "Sign in"
                    color: cOnPrimary
                    font.pixelSize: px(15)
                    font.weight: Font.Medium
                }
                Image {
                    anchors.right: parent.right
                    anchors.rightMargin: px(18)
                    anchors.verticalCenter: parent.verticalCenter
                    width: px(18); height: px(18)
                    source: "icons/arrow.svg"
                }
                MouseArea {
                    id: loginArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: attemptLogin()
                }
            }

            // Session selector.
            Item {
                id: sessionSelector
                width: parent.width
                height: px(20)
                Row {
                    anchors.centerIn: parent
                    spacing: px(5)
                    Text {
                        text: "Session: " + sessionName
                        color: cOnSurfaceVariant
                        font.pixelSize: px(12)
                    }
                    Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: px(14); height: px(14)
                        source: "icons/chevron.svg"
                        rotation: sessionMenuOpen ? 180 : 0
                        Behavior on rotation { NumberAnimation { duration: 160 } }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sessionMenuOpen = !sessionMenuOpen
                }
            }
        }
    }

    // ---- session menu --------------------------------------------------
    Rectangle {
        id: sessionMenu
        opacity: sessionMenuOpen && typeof sessionModel !== "undefined" && sessionModel.count > 0 ? 1 : 0
        visible: opacity > 0
        z: 4
        anchors.top: card.bottom
        anchors.topMargin: px(-20)
        anchors.horizontalCenter: card.horizontalCenter
        width: card.width
        height: Math.min(sessionColumn.implicitHeight + px(12), px(220))
        radius: px(18)
        color: cSurfaceHigh
        border.color: cOutlineVariant
        border.width: 1
        clip: true
        scale: sessionMenuOpen ? 1 : 0.96
        transformOrigin: Item.Top
        Behavior on opacity { NumberAnimation { duration: 140 } }
        Behavior on scale { NumberAnimation { duration: 140 } }
        Flickable {
            id: sessionList
            anchors.fill: parent
            anchors.margins: px(6)
            contentWidth: width
            contentHeight: sessionColumn.implicitHeight
            clip: true
            Column {
                id: sessionColumn
                width: parent.width
                spacing: px(2)
                Repeater {
                    model: sessionModel
                    delegate: Rectangle {
                        width: parent.width
                        height: px(38)
                        radius: px(12)
                        color: index === selectedSession ? cPrimaryContainer : (sessionMouse.containsMouse ? cSurfaceContainer : "transparent")
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: px(12)
                            anchors.verticalCenter: parent.verticalCenter
                            text: model.name
                            color: index === selectedSession ? cOnPrimaryContainer : cOnSurface
                            font.pixelSize: px(13)
                        }
                        MouseArea {
                            id: sessionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                selectedSession = index
                                sessionMenuOpen = false
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- status toast --------------------------------------------------
    Rectangle {
        visible: notice !== "" && !sessionMenuOpen
        z: 5
        anchors.bottom: card.top
        anchors.bottomMargin: px(14)
        anchors.horizontalCenter: card.horizontalCenter
        width: noticeText.implicitWidth + px(40)
        height: px(42)
        radius: px(21)
        color: noticeError ? cError : cPositive
        Text {
            id: noticeText
            anchors.centerIn: parent
            text: notice
            color: "#601410"
            font.pixelSize: px(13)
            font.weight: Font.Medium
        }
        Timer {
            interval: 4000
            running: parent.visible
            onTriggered: notice = ""
        }
    }

    // ---- power / keyboard ---------------------------------------------
    Row {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: px(34)
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: px(12)
        z: 4

        Rectangle {
            visible: showPower && typeof sddm !== "undefined"
            width: px(46); height: px(46)
            radius: px(15)
            color: cSurfaceContainer
            opacity: powerRebootArea.containsMouse ? 0.95 : 0.72
            border.color: cOutlineVariant
            border.width: 1
            Image {
                anchors.centerIn: parent
                width: px(20); height: px(20)
                source: "icons/reboot.svg"
            }
            MouseArea {
                id: powerRebootArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.reboot()
            }
        }

        Rectangle {
            visible: showPower && typeof sddm !== "undefined"
            width: px(46); height: px(46)
            radius: px(15)
            color: cSurfaceContainer
            opacity: powerOffArea.containsMouse ? 0.95 : 0.72
            border.color: cOutlineVariant
            border.width: 1
            Image {
                anchors.centerIn: parent
                width: px(20); height: px(20)
                source: "icons/power.svg"
            }
            MouseArea {
                id: powerOffArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.powerOff()
            }
        }

        Rectangle {
            visible: showPower && typeof sddm !== "undefined"
            width: px(46); height: px(46)
            radius: px(15)
            color: cSurfaceContainer
            opacity: logoutArea.containsMouse ? 0.95 : 0.72
            border.color: cOutlineVariant
            border.width: 1
            Image {
                anchors.centerIn: parent
                width: px(20); height: px(20)
                source: "icons/logout.svg"
            }
            MouseArea {
                id: logoutArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    // SDDM has no greeter-side logout call; point to Plasma's
                    // session action instead of silently doing nothing.
                    noticeError = false
                    notice = "Logout: sign in, then Plasma menu → Leave → Logout"
                }
            }
        }

        Rectangle {
            visible: typeof keyboard !== "undefined" && keyboard.layouts.length > 1
            width: px(46); height: px(46)
            radius: px(15)
            color: cSurfaceContainer
            opacity: keyboardArea.containsMouse ? 0.95 : 0.72
            border.color: cOutlineVariant
            border.width: 1
            Image {
                anchors.centerIn: parent
                width: px(20); height: px(20)
                source: "icons/keyboard.svg"
            }
            MouseArea {
                id: keyboardArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    var next = keyboard.currentLayout + 1
                    keyboard.currentLayout = next >= keyboard.layouts.length ? 0 : next
                }
            }
        }
    }
}
