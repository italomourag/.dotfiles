import QtQuick
import Qt5Compat.GraphicalEffects
import SddmComponents 2.0

Item {
    id: frame
    property int sessionIndex: sessionModel.lastIndex
    property string userName: userModel.lastUser
    property bool showCross: false
    property alias input: passwdInput

    readonly property int logoSize: 200
    readonly property int fadeDuration: 2500
    readonly property int logoOffsetFromTop: 155
    readonly property int spacingLogoToPasswd: -5

    Connections {
        target: sddm

        function onLoginSucceeded() {}

        function onLoginFailed() {
            frame.showCross = true
            passwdInput.echoMode = TextInput.Password
            passwdInput.color = textColor
            passwdInput.text = ""
            passwdInput.forceActiveFocus()
        }
    }

    Item {
        id: loginItem
        anchors.centerIn: parent
        width: parent.width
        height: parent.height
        focus: true

        Image {
            id: archLogo
            anchors {
                top: parent.top
                topMargin: logoOffsetFromTop
                horizontalCenter: parent.horizontalCenter
            }
            width: logoSize
            height: logoSize
            source: "/usr/share/sddm/themes/minimal/arch.png"
            fillMode: Image.PreserveAspectFit
            opacity: 0

            OpacityAnimator {
                target: archLogo
                from: 0; to: 1
                duration: fadeDuration
                easing.type: Easing.InOutQuad
                running: true
            }
        }

        Rectangle {
            id: passwdInputRec
            anchors {
                top: archLogo.bottom
                topMargin: spacingLogoToPasswd
                horizontalCenter: parent.horizontalCenter
            }
            width: 260
            height: 35
            radius: 3
            color: "#55000000"

            TextInput {
                id: passwdInput
                anchors.fill: parent
                clip: true
                focus: true
                color: textColor
                font.pointSize: 10
                selectByMouse: true
                selectionColor: "#a8d6ec"
                echoMode: TextInput.Password
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter

                onActiveFocusChanged: {
                    if (activeFocus) {
                        frame.showCross = false
                        echoMode = TextInput.Password
                        color = textColor
                        text = ""
                    }
                }

                onAccepted: {
                    if (text.length === 0) return
                    frame.showCross = false
                    sddm.login(userName, text, sessionIndex)
                }

                KeyNavigation.tab: loginButton
                KeyNavigation.backtab: shutdownButton

                Timer {
                    interval: 200
                    running: true
                    onTriggered: passwdInput.forceActiveFocus()
                }
            }

            Text {
                id: crossMark
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                visible: showCross
                text: "✘"
                color: "#ff0000"
                font.pointSize: 14
                font.weight: Font.Bold
            }

            ImgButton {
                id: loginButton
                height: parent.height
                width: height
                visible: !showCross
                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                }
                normalImg: "icons/login_normal.png"
                hoverImg: "icons/login_normal.png"
                pressImg: "icons/login_press.png"
                onClicked: {
                    if (passwdInput.text.length === 0) return
                    frame.showCross = false
                    sddm.login(userName, passwdInput.text, sessionIndex)
                }
                KeyNavigation.tab: shutdownButton
                KeyNavigation.backtab: passwdInput
            }
        }
    }
}
