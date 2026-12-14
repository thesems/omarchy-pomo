import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import "Model.js" as Model

Rectangle {
    id: root
    required property var service
    signal dismissed()
    color: Commons.Color.background
    Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
    focus: true
    Keys.onEscapePressed: root.dismissed()
    LayoutMirroring.enabled: Commons.I18n.rightToLeft
    LayoutMirroring.childrenInherit: true
    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - Style.space(48), Style.space(620))
        spacing: Style.space(24)
        PlainText {
            Layout.fillWidth: true
            text: strings.t(root.service.timerState.phase === "long" ? "long" : "short")
            color: Commons.Color.accent
            font.pixelSize: Style.font.subtitle
            font.letterSpacing: 2
            horizontalAlignment: Text.AlignHCenter
        }
        PlainText {
            Layout.fillWidth: true
            text: root.service.clock
            font.pixelSize: Math.round(Math.min(root.width, root.height) * 0.18)
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
        }
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: Math.min(Style.space(340), root.width * 0.5)
            Layout.preferredHeight: Style.space(4)
            color: Util.alpha(Commons.Color.foreground, 0.12)
            Rectangle {
                height: parent.height
                width: parent.width * Math.max(0, Math.min(1, root.service.timerState.remaining / Model.duration(root.service.timerState.phase)))
                color: Commons.Color.accent
            }
        }
        PlainText {
            Layout.fillWidth: true
            text: strings.t("breakTitle")
            font.pixelSize: Style.font.title
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }
        PlainText {
            Layout.fillWidth: true
            text: strings.t("breakTip")
            font.pixelSize: Style.font.subtitle
            opacity: 0.65
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }
    }
    PlainText {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Style.space(40)
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - Style.space(48)
        text: strings.t("breakDismiss")
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        opacity: 0.55
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.dismissed()
    }
}
