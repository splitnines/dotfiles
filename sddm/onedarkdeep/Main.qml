import QtQuick 2.15
import SddmComponents 2.0 as SDDM

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "black"
    property color ink: "#d6e0e8"
    property color muted: "#82909e"
    property color accent: "#0099cc" // cyan from the Arch wallpaper
    property color inputColor: "#a619222b"
    property int sessionIndex: session.index
    property date now: new Date()

    SDDM.TextConstants { id: words }
    Timer { interval: 15000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
    }

    // The Aerial-style controls live in the corners, off the logo.
    SessionComboBox {
        id: session
        x: 22; y: 16
        width: 146; height: 24
        model: sessionModel; index: sessionModel.lastIndex
        color: "transparent"; menuColor: "#f0081016"
        textColor: root.ink; borderColor: "transparent"
        focusColor: root.accent; hoverColor: "#16435b"
        font.family: "JetBrains Mono"; font.pixelSize: 12
        rowDelegate: Text {
            anchors.fill: parent
            anchors.leftMargin: 10
            verticalAlignment: Text.AlignVCenter
            color: root.ink
            font.family: "JetBrains Mono"
            font.pixelSize: 12
            text: parent.modelItem ? parent.modelItem.name : ""
        }
        KeyNavigation.tab: username
    }

    Row {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 20
        spacing: 16
        Text {
            text: words.reboot
            color: root.muted; font.pixelSize: 12
            visible: sddm.canReboot
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sddm.reboot() }
        }
        Text {
            text: words.shutdown
            color: root.muted; font.pixelSize: 12
            visible: sddm.canPowerOff
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: sddm.powerOff() }
        }
    }

    // Aerial's clock and two small input rows, without a surrounding card.
    Column {
        id: loginArea
        width: Math.min(340, root.width * 0.30)
        x: Math.max(16, root.width * 0.045)
        y: Math.max(50, Math.min(root.height - height - 16, root.height * 0.67))
        spacing: 7

        Text {
            width: parent.width
            text: Qt.formatTime(root.now, "HH:mm")
            horizontalAlignment: Text.AlignHCenter
            color: root.ink
            font.pixelSize: 48
            font.family: "JetBrains Mono"
        }
        Text {
            width: parent.width
            text: Qt.formatDate(root.now, "dddd, MMMM d, yyyy")
            horizontalAlignment: Text.AlignHCenter
            color: root.ink
            font.pixelSize: 13
            font.family: "JetBrains Mono"
        }
        Item { width: 1; height: 9 }
        Row {
            width: parent.width; height: 28; spacing: 8
            Text {
                width: 74; height: parent.height
                text: words.userName
                color: root.muted; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            SDDM.TextBox {
                id: username
                width: parent.width - 82; height: parent.height
                text: userModel.lastUser
                color: root.inputColor; textColor: root.ink
                radius: 8
                borderColor: "transparent"; focusColor: root.accent
                font.pixelSize: 13
                KeyNavigation.tab: password
                Keys.onReturnPressed: root.login()
                Keys.onEnterPressed: root.login()
            }
        }
        Row {
            width: parent.width; height: 28; spacing: 8
            Text {
                width: 74; height: parent.height
                text: words.password
                color: root.muted; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            SDDM.PasswordBox {
                id: password
                width: parent.width - 82 - 30; height: parent.height
                color: root.inputColor; textColor: root.ink
                radius: 8
                borderColor: "transparent"; focusColor: root.accent
                font.pixelSize: 13
                KeyNavigation.tab: loginButton
                Keys.onReturnPressed: root.login()
                Keys.onEnterPressed: root.login()
            }
            Rectangle {
                id: loginButton
                width: 30; height: parent.height
                color: loginMouse.containsMouse ? root.accent : "#303a44"
                radius: 8
                Text {
                    anchors.centerIn: parent
                    text: "›"
                    color: root.ink
                    font.pixelSize: 22
                }
                MouseArea {
                    id: loginMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.login()
                }
                Keys.onReturnPressed: root.login()
                Keys.onEnterPressed: root.login()
                KeyNavigation.tab: username
            }
        }
        Text {
            id: message
            x: 82; width: parent.width - 82; height: 18
            color: "#e06c75"; font.pixelSize: 11
            elide: Text.ElideRight
        }
    }

    function login() { sddm.login(username.text, password.text, sessionIndex) }
    Connections {
        target: sddm
        function onLoginFailed() { password.text = ""; message.text = words.loginFailed; password.focus = true }
        function onLoginSucceeded() { message.text = words.loginSucceeded; message.color = root.accent }
        function onInformationMessage(text) { message.text = text }
    }
    Component.onCompleted: {
        if (username.text) password.focus = true
        else username.focus = true
    }
}
