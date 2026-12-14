import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Model.js" as Model

BarWidget {
    id: root
    moduleName: "semir.pomo"
    // The preview may inject a fake service without changing the real timer.
    property var previewService: null
    readonly property var service: previewService || (bar && bar.shell ? bar.shell.serviceFor(moduleName) : null)
    readonly property var timerState: service ? service.timerState : Model.initial()
    readonly property int todayCount: service ? service.totals.count : 0
    readonly property int todayMinutes: service ? service.totals.minutes : 0
    readonly property color ink: Commons.Color.popups.text
    readonly property color accent: Commons.Color.accent
    readonly property alias popupSurface: popup
    property bool popupOpen: false
    readonly property bool opened: popupOpen
    function close() { popupOpen = false }
    function open() { popupOpen = true }
    function togglePanel() { popupOpen = !popupOpen }
    function number(value) { return Commons.I18n.formatNumber(value) }
    readonly property string summary: strings.tn("sessions", todayCount).arg(number(todayCount)) + " · " + strings.t("focused").arg(number(todayMinutes))
    Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
    implicitWidth: face.implicitWidth
    implicitHeight: face.implicitHeight

    WidgetButton {
        id: face
        anchors.fill: parent
        bar: root.bar
        text: Model.clock(root.timerState.remaining)
        labelVisible: false
        fixedWidth: timerFace.implicitWidth + scaledHorizontalMargin * 2
        Row {
            id: timerFace
            anchors.centerIn: parent
            spacing: Style.space(6)
            PlainText {
                text: "󰔛"
                color: face.foreground
                font.pixelSize: Math.round(Style.font.body * 1.5)
                anchors.verticalCenter: parent.verticalCenter
            }
            PlainText {
                text: face.text
                color: face.foreground
                font.pixelSize: Style.font.body
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        foreground: root.timerState.running && root.timerState.phase === "focus" ? root.accent : (root.bar ? root.bar.barForeground : Commons.Color.foreground)
        dimmed: root.timerState.started && !root.timerState.running
        useActiveColor: false
        tooltipText: strings.t("tooltip").arg(root.summary)
        onPressed: function(button) {
            if (button === Qt.RightButton && root.service) root.service.toggle()
            else root.togglePanel()
        }
    }

    PopupCard {
        id: popup
        anchorItem: root
        bar: root.bar
        owner: root
        open: root.popupOpen
        contentWidth: popup.fittedContentWidth(Style.space(310))
        contentHeight: popup.fittedContentHeight(content.implicitHeight)
        ColumnLayout {
            id: content
            width: parent.width
            spacing: Style.space(14)
            RowLayout {
                Layout.fillWidth: true
                PlainText { text: "POMODORO"; font.pixelSize: Style.font.caption; font.letterSpacing: 1.5; font.bold: true }
                Item { Layout.fillWidth: true }
                PlainText { text: strings.t(root.timerState.phase); color: root.accent; font.pixelSize: Style.font.caption }
            }
            PlainText {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Model.clock(root.timerState.remaining)
                font.pixelSize: Math.round(Style.font.displayLarge * 1.65)
                font.bold: true
                color: root.timerState.started && !root.timerState.running ? Util.alpha(root.ink, 0.55) : root.ink
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: Style.space(3)
                color: Util.alpha(root.ink, 0.13)
                Rectangle {
                    height: parent.height
                    width: parent.width * Math.max(0, Math.min(1, 1 - root.timerState.remaining / Model.duration(root.timerState.phase)))
                    color: root.accent
                }
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Style.space(8)
                Button {
                    objectName: "toggleButton"
                    text: strings.t(root.timerState.running ? "pause" : root.timerState.started ? "resume" : "start")
                    iconText: root.timerState.running ? "󰏤" : "󰐊"
                    foreground: root.ink
                    accent: root.accent
                    bordered: true
                    focusable: true
                    selected: root.timerState.running
                    enabled: root.service && root.service.loaded
                    onClicked: root.service.toggle()
                }
                Button {
                    objectName: "resetButton"
                    iconText: "󰑐"
                    tooltipText: strings.t("reset")
                    foreground: root.ink
                    bordered: true
                    focusable: true
                    enabled: root.service && root.timerState.started
                    onClicked: root.service.reset()
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Style.space(4)
                Repeater {
                    model: ["focus", "short", "long"]
                    Button {
                        required property string modelData
                        Layout.fillWidth: true
                        text: strings.t(modelData) + "\n" + strings.t("minutes").arg(root.number(Model.duration(modelData) / 60000))
                        selected: root.timerState.phase === modelData
                        foreground: root.ink
                        accent: root.accent
                        focusable: true
                        enabled: root.service && !root.timerState.started
                        opacity: enabled || selected ? 1 : 0.45
                        onClicked: root.service.selectPhase(modelData)
                    }
                }
            }
            PanelSeparator { Layout.fillWidth: true; foreground: root.ink }
            PlainText { text: strings.t("today"); font.pixelSize: Style.font.caption; font.letterSpacing: 1.5; font.bold: true }
            Row {
                spacing: Style.space(9)
                Repeater {
                    model: 8
                    Rectangle {
                        required property int index
                        width: Style.space(11); height: width; radius: width / 2
                        color: index < root.todayCount ? root.accent : "transparent"
                        border.width: index < root.todayCount ? 0 : 1
                        border.color: Util.alpha(root.ink, 0.25)
                    }
                }
                PlainText { visible: root.todayCount > 8; text: "+" + root.number(root.todayCount - 8); font.pixelSize: Style.font.caption }
            }
            PlainText { Layout.fillWidth: true; text: root.summary; wrapMode: Text.Wrap }
            PanelSeparator { Layout.fillWidth: true; foreground: root.ink }
            RowLayout {
                Layout.fillWidth: true
                PlainText { text: strings.t("sound"); font.pixelSize: Style.font.caption; font.bold: true }
                Item { Layout.fillWidth: true }
                PlainText { text: strings.t("focusOnly"); font.pixelSize: Style.font.caption; opacity: 0.55 }
            }
            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: Style.space(2)
                rowSpacing: Style.space(2)
                Repeater {
                    model: ["off", "rain", "cafe", "brown", "ambient"]
                    Button {
                        required property string modelData
                        Layout.fillWidth: true
                        text: strings.t(modelData)
                        fontSize: Style.font.caption
                        horizontalPadding: Style.space(5)
                        selected: modelData === "rain" ? Model.isRain(root.timerState.music) : modelData === "cafe" ? Model.isCafe(root.timerState.music) : root.timerState.music === modelData
                        foreground: root.ink
                        accent: root.accent
                        focusable: true
                        enabled: !!root.service
                        onClicked: root.service.selectMusic(modelData === "rain" ? (Model.isRain(root.timerState.music) ? root.timerState.music : "rain-light") : modelData === "cafe" ? (Model.isCafe(root.timerState.music) ? root.timerState.music : "cafe-jazz") : modelData)
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                visible: Model.isRain(root.timerState.music)
                spacing: Style.space(4)
                Repeater {
                    model: ["rain-light", "rain-calm", "rain"]
                    Button {
                        required property string modelData
                        Layout.fillWidth: true
                        text: strings.t(modelData === "rain" ? "windowRain" : modelData === "rain-light" ? "gentleRain" : "steadyRain")
                        selected: root.timerState.music === modelData
                        foreground: root.ink
                        accent: root.accent
                        fontSize: Style.font.caption
                        horizontalPadding: Style.space(6)
                        bordered: true
                        focusable: true
                        enabled: !!root.service
                        onClicked: root.service.selectMusic(modelData)
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                visible: Model.isCafe(root.timerState.music)
                spacing: Style.space(4)
                Repeater {
                    model: ["cafe-jazz", "cafe-bossa"]
                    Button {
                        required property string modelData
                        Layout.fillWidth: true
                        text: strings.t(modelData)
                        selected: root.timerState.music === modelData
                        foreground: root.ink
                        accent: root.accent
                        fontSize: Style.font.caption
                        bordered: true
                        focusable: true
                        enabled: !!root.service
                        onClicked: root.service.selectMusic(modelData)
                    }
                }
            }
            PlainText {
                Layout.fillWidth: true
                visible: Model.isRain(root.timerState.music) || Model.isCafe(root.timerState.music)
                text: strings.t(root.timerState.music + ".description")
                font.pixelSize: Style.font.caption
                opacity: 0.6
                wrapMode: Text.Wrap
            }
            RowLayout {
                Layout.fillWidth: true
                visible: root.timerState.music !== "off"
                PlainText { text: strings.t("volume"); font.pixelSize: Style.font.caption }
                Slider {
                    Layout.fillWidth: true
                    from: 0; to: 100; stepSize: 5
                    value: root.timerState.volume
                    onMoved: if (root.service) root.service.setVolume(value)
                }
                PlainText { text: root.number(root.timerState.volume) + "%"; font.pixelSize: Style.font.caption }
            }
            PlainText {
                Layout.fillWidth: true
                visible: root.service && root.service.error !== ""
                text: root.service ? root.service.error : ""
                color: Commons.Color.urgent
                wrapMode: Text.Wrap
                font.pixelSize: Style.font.caption
            }
        }
    }
}
