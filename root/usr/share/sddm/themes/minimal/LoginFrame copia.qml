import QtQuick
import Qt5Compat.GraphicalEffects
import SddmComponents 2.0

Item {
    id: frame
    property int sessionIndex: sessionModel.lastIndex
    property string userName: userModel.lastUser
    property bool isProcessing: glowAnimation.running
    property alias input: passwdInput
    property alias button: loginButton

    // -------------------------------------------------------
    readonly property int logoSize: 120
    readonly property int logoTopMargin: 20
    readonly property int clockTopMargin: 24
    readonly property int fadeDuration: 1400
    readonly property real avatarTopRatio: -0.10
    // -------------------------------------------------------

    Connections {
        target: sddm
        function onLoginSucceeded() {
            glowAnimation.running = false
            Qt.quit()
        }
        function onLoginFailed() {
            passwdInput.echoMode = TextInput.Normal
            passwdInput.text = textConstants.loginFailed
            passwdInput.focus = false
            passwdInput.color = "#e7b222"
            glowAnimation.running = false
        }
    }

    Item {
        id: loginItem
        anchors.centerIn: parent
        width: parent.width
        height: parent.height

        UserAvatar {
            id: userIconRec
            anchors {
                top: parent.top
                topMargin: parent.height * avatarTopRatio
                horizontalCenter: parent.horizontalCenter
            }
            width: 130
            height: 130
            source: userFrame.currentIconPath
            onClicked: {
                root.state = "stateUser"
                userFrame.focus = true
            }
        }

        Glow {
            id: avatarGlow
            anchors.fill: userIconRec
            radius: 0
            samples: 17
            color: "#99ffffff"
            source: userIconRec

            SequentialAnimation on radius {
                id: glowAnimation
                running: false
                alwaysRunToEnd: true
                loops: Animation.Infinite
                PropertyAnimation { to: 20 ; duration: 2000 }
                PropertyAnimation { to: 0 ; duration: 2000 }
            }
        }

        Image {
            id: archLogo
            anchors {
                top: userIconRec.bottom
                topMargin: logoTopMargin
                horizontalCenter: parent.horizontalCenter
            }
            width: logoSize
            height: logoSize
            source: "/usr/share/sddm/themes/minimal/arch.png"
            fillMode: Image.PreserveAspectFit
            opacity: 0

            OpacityAnimator {
                target: archLogo
                from: 0
                to: 1
                duration: fadeDuration
                easing.type: Easing.InOutQuad
                running: true
            }
        }

        Column {
            id: clockArea
            anchors {
                top: archLogo.bottom
                topMargin: clockTopMargin
                horizontalCenter: parent.horizontalCenter
            }
            spacing: 8

            function formatDatePtBr() {
                const dias = ["Domingo","Segunda-feira","Terça-feira","Quarta-feira","Quinta-feira","Sexta-feira","Sábado"]
                const meses = ["janeiro","fevereiro","março","abril","maio","junho","julho","agosto","setembro","outubro","novembro","dezembro"]
                const d = new Date()
                return dias[d.getDay()] + ", " + d.getDate() + " de " + meses[d.getMonth()] + " de " + d.getFullYear()
            }

            function updateClock() {
                timeText.text = Qt.formatTime(new Date(), "hh:mm")
                dateText.text = formatDatePtBr()
            }

            Component.onCompleted: updateClock()

            Text {
                id: timeText
                anchors.horizontalCenter: parent.horizontalCenter
                text: ""
                color: textColor
                font.pointSize: 28
                font.weight: Font.Bold
            }

            Text {
                id: dateText
                anchors.horizontalCenter: parent.horizontalCenter
                text: ""
                color: textColor
                font.pointSize: 11
                font.weight: Font.Bold
                opacity: 0.85
            }

            Timer {
                interval: 1000
                repeat: true
                running: true
                onTriggered: clockArea.updateClock()
            }
        }

        Rectangle {
            id: passwdInputRec
            visible: !isProcessing
            anchors {
                top: clockArea.bottom
                topMargin: 10
                horizontalCenter: parent.horizontalCenter
            }
            width: 260
            height: 35
            radius: 3
            color: "#55000000"

            TextInput {
                id: passwdInput
                anchors.fill: parent
                anchors.leftMargin: 0
                anchors.rightMargin: 0
                clip: true
                focus: true
                color: textColor
                font.pointSize: 10
                selectByMouse: true
                selectionColor: "#a8d6ec"
                echoMode: TextInput.Password
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                onFocusChanged: {
                    if (focus) {
                        color = textColor
                        echoMode = TextInput.Password
                        text = ""
                    }
                }
                onAccepted: {
                    glowAnimation.running = true
                    sddm.login(userName, passwdInput.text, sessionIndex)
                }
                KeyNavigation.backtab: {
                    if (sessionButton.visible) {
                        return sessionButton
                    }
                    else if (userButton.visible) {
                        return userButton
                    }
                    else {
                        return shutdownButton
                    }
                }
                KeyNavigation.tab: loginButton
                Timer {
                    interval: 200
                    running: true
                    onTriggered: passwdInput.forceActiveFocus()
                }
            }

            ImgButton {
                id: loginButton
                height: passwdInput.height
                width: height
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                normalImg: "icons/login_normal.png"
                hoverImg: "icons/login_normal.png"
                pressImg: "icons/login_press.png"
                onClicked: {
                    glowAnimation.running = true
                    sddm.login(userName, passwdInput.text, sessionIndex)
                }
                KeyNavigation.tab: shutdownButton
                KeyNavigation.backtab: passwdInput
            }
        }
    }
}
