import QtQuick
import Qt5Compat.GraphicalEffects
import SddmComponents 2.0

Rectangle {
    id: root
    width: 640
    height: 480
    state: "stateLogin"

    readonly property int hMargin: 40
    readonly property int vMargin: 30
    readonly property int m_powerButtonSize: 30
    readonly property color textColor: "#ffffff"
    readonly property string clockSeparator: " / "

    function formatDatePtBr() {
        const dias = ["Domingo","Segunda-feira","Terça-feira","Quarta-feira","Quinta-feira","Sexta-feira","Sábado"]
        const meses = ["janeiro","fevereiro","março","abril","maio","junho","julho","agosto","setembro","outubro","novembro","dezembro"]
        const d = new Date()
        return dias[d.getDay()] + ", " + d.getDate() + " de " + meses[d.getMonth()] + " de " + d.getFullYear()
    }

    TextConstants { id: textConstants }

    states: [
        State {
            name: "statePower"
            PropertyChanges { target: loginFrame; opacity: 0 }
            PropertyChanges { target: powerFrame; opacity: 1 }
            PropertyChanges { target: sessionFrame; opacity: 0 }
            PropertyChanges { target: userFrame; opacity: 0 }
            PropertyChanges { target: bgBlur; radius: 30 }
        },
        State {
            name: "stateSession"
            PropertyChanges { target: loginFrame; opacity: 0 }
            PropertyChanges { target: powerFrame; opacity: 0 }
            PropertyChanges { target: sessionFrame; opacity: 1 }
            PropertyChanges { target: userFrame; opacity: 0 }
            PropertyChanges { target: bgBlur; radius: 30 }
        },
        State {
            name: "stateUser"
            PropertyChanges { target: loginFrame; opacity: 0 }
            PropertyChanges { target: powerFrame; opacity: 0 }
            PropertyChanges { target: sessionFrame; opacity: 0 }
            PropertyChanges { target: userFrame; opacity: 1 }
            PropertyChanges { target: bgBlur; radius: 30 }
        },
        State {
            name: "stateLogin"
            PropertyChanges { target: loginFrame; opacity: 1 }
            PropertyChanges { target: powerFrame; opacity: 0 }
            PropertyChanges { target: sessionFrame; opacity: 0 }
            PropertyChanges { target: userFrame; opacity: 0 }
            PropertyChanges { target: bgBlur; radius: 0 }
        }
    ]

    transitions: Transition {
        PropertyAnimation { duration: 100; properties: "opacity" }
        PropertyAnimation { duration: 300; properties: "radius" }
    }

    Repeater {
        model: screenModel
        Background {
            x: geometry.x; y: geometry.y; width: geometry.width; height: geometry.height
            source: config.background
            fillMode: Image.Tile
            onStatusChanged: {
                if (status == Image.Error && source !== config.defaultBackground)
                    source = config.defaultBackground
            }
        }
    }

    Item {
        id: mainFrame
        property variant geometry: screenModel.geometry(screenModel.primary)
        x: geometry.x; y: geometry.y; width: geometry.width; height: geometry.height

        Image {
            id: mainFrameBackground
            anchors.fill: parent
            source: config.background
        }

        FastBlur {
            id: bgBlur
            anchors.fill: mainFrameBackground
            source: mainFrameBackground
            radius: 0
        }

        Item {
            id: centerArea
            width: parent.width
            height: parent.height / 3
            anchors.top: parent.top
            anchors.topMargin: parent.height / 5

            PowerFrame {
                id: powerFrame
                anchors.fill: parent
                enabled: root.state == "statePower"
                onNeedClose: {
                    root.state = "stateLogin"
                    loginFrame.input.forceActiveFocus()
                }
                onNeedShutdown: sddm.powerOff()
                onNeedRestart: sddm.reboot()
                onNeedSuspend: sddm.suspend()
            }

            SessionFrame {
                id: sessionFrame
                anchors.fill: parent
                enabled: root.state == "stateSession"
                onSelected: (index) => {
                    root.state = "stateLogin"
                    loginFrame.sessionIndex = index
                    loginFrame.input.forceActiveFocus()
                }
                onNeedClose: {
                    root.state = "stateLogin"
                    loginFrame.input.forceActiveFocus()
                }
            }

            UserFrame {
                id: userFrame
                anchors.fill: parent
                enabled: root.state == "stateUser"
                onSelected: (userName) => {
                    root.state = "stateLogin"
                    loginFrame.userName = userName
                    loginFrame.input.forceActiveFocus()
                }
                onNeedClose: {
                    root.state = "stateLogin"
                    loginFrame.input.forceActiveFocus()
                }
            }

            LoginFrame {
                id: loginFrame
                anchors.fill: parent
                enabled: root.state == "stateLogin"
                opacity: 0
                transformOrigin: Item.Top
            }
        }

        // Barra inferior: info à esquerda, botões à direita
        Item {
            id: bottomBar
            anchors {
                bottom: parent.bottom
                left: parent.left
                right: parent.right
            }
            height: parent.height / 7

            // Relógio, data e sessão — lado esquerdo
            Column {
                anchors {
                    left: parent.left
                    leftMargin: hMargin
                    verticalCenter: parent.verticalCenter
                }
                spacing: 2

                Row {
                    spacing: 0

                    Text {
                        id: timeText
                        text: ""
                        color: textColor
                        font.pointSize: 13
                        font.weight: Font.Bold
                    }
                    Text {
                        id: dateText
                        text: ""
                        color: textColor
                        font.pointSize: 13
                        font.weight: Font.Bold
                        opacity: 0.85
                    }
                }

                Text {
                    id: userInfoText
                    color: textColor
                    font.pointSize: 13
                    font.weight: Font.Bold
                    opacity: 0.80

                    function getSessionName() {
                        return sessionModel.data(sessionModel.index(loginFrame.sessionIndex, 0), 260) || ""
                    }
                    function getSessionType() {
                        const path = sessionModel.data(sessionModel.index(loginFrame.sessionIndex, 0), 257) || ""
                        return path.indexOf("wayland") >= 0 ? "Wayland" : "Xlibre"
                    }
                    function updateUserInfo() {
                        text = loginFrame.userName + ", " + getSessionName() + "/" + getSessionType()
                    }

                    Connections {
                        target: loginFrame
                        function onSessionIndexChanged() { userInfoText.updateUserInfo() }
                        function onUserNameChanged() { userInfoText.updateUserInfo() }
                    }
                }
            }

            // Botões de power/sessão/usuário — lado direito
            Row {
                spacing: 20
                anchors {
                    right: parent.right
                    rightMargin: hMargin
                    verticalCenter: parent.verticalCenter
                }

                ImgButton {
                    id: sessionButton
                    width: m_powerButtonSize
                    height: m_powerButtonSize
                    visible: sessionFrame.isMultipleSessions()
                    normalImg: sessionFrame.getCurrentSessionIconIndicator()
                    onClicked: {
                        root.state = "stateSession"
                        sessionFrame.focus = true
                    }
                    onEnterPressed: sessionFrame.currentItem.forceActiveFocus()
                    KeyNavigation.tab: loginFrame.input
                    KeyNavigation.backtab: {
                        if (userButton.visible) return userButton
                        else return shutdownButton
                    }
                }

                ImgButton {
                    id: userButton
                    width: m_powerButtonSize
                    height: m_powerButtonSize
                    visible: userFrame.isMultipleUsers()
                    normalImg: "icons/switchframe/userswitch_normal.png"
                    hoverImg: "icons/switchframe/userswitch_hover.png"
                    pressImg: "icons/switchframe/userswitch_press.png"
                    onClicked: {
                        root.state = "stateUser"
                        userFrame.focus = true
                    }
                    onEnterPressed: userFrame.currentItem.forceActiveFocus()
                    KeyNavigation.backtab: shutdownButton
                    KeyNavigation.tab: {
                        if (sessionButton.visible) return sessionButton
                        else return loginFrame.input
                    }
                }

                ImgButton {
                    id: shutdownButton
                    width: m_powerButtonSize
                    height: m_powerButtonSize
                    normalImg: "icons/switchframe/powermenu.png"
                    onClicked: {
                        root.state = "statePower"
                        powerFrame.focus = true
                    }
                    onEnterPressed: powerFrame.shutdown.focus = true
                    KeyNavigation.backtab: loginFrame.input
                    KeyNavigation.tab: {
                        if (userButton.visible) return userButton
                        else if (sessionButton.visible) return sessionButton
                        else return loginFrame.input
                    }
                }
            }
        }

        Timer {
            interval: 1000
            repeat: true
            running: true
            onTriggered: {
                timeText.text = Qt.formatTime(new Date(), "hh:mm")
                dateText.text = clockSeparator + formatDatePtBr()
            }
        }

        Component.onCompleted: {
            timeText.text = Qt.formatTime(new Date(), "hh:mm")
            dateText.text = clockSeparator + formatDatePtBr()
            userInfoText.updateUserInfo()
        }

        MouseArea {
            z: -1
            anchors.fill: parent
            onClicked: {
                root.state = "stateLogin"
                loginFrame.input.forceActiveFocus()
            }
        }
    }
}
