import QtQuick
import QtQuick.Controls as Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
    id: root
    moduleName: "clcoder.pomodoro"
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight
    property bool popupOpen: false
    property bool working: true
    property bool running: false
    property int workMinutes: 25
    property int breakMinutes: 5
    property int remaining: 1500
    property int cycleDuration: 1500
    property double deadline: 0
    function close() { popupOpen = false }
    function duration() { return (working ? workMinutes : breakMinutes) * 60 }
    function resetTimer() { running = false; cycleDuration = duration(); remaining = cycleDuration }
    function toggleTimer() {
        if (running) { remaining = Math.max(0, Math.ceil((deadline - Date.now()) / 1000)); running = false }
        else { if (remaining <= 0) remaining = duration(); deadline = Date.now() + remaining * 1000; running = true }
    }
    function clockText() { return Math.floor(remaining / 60) + ":" + (remaining % 60 < 10 ? "0" : "") + remaining % 60 }
    Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
    Timer {
        interval: 250; repeat: true; running: root.running
        onTriggered: {
            root.remaining = Math.max(0, Math.ceil((root.deadline - Date.now()) / 1000))
            if (root.remaining === 0) {
                root.running = false
                root.bar.run("omarchy-notification-send 'Pomodoro' '" + (root.working ? "Work finished" : "Break finished") + "'")
                root.working = !root.working
                root.cycleDuration = root.duration()
                root.remaining = root.cycleDuration
            }
        }
    }
    WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: "󰔟 " + root.clockText()
        tooltipText: root.working ? strings.t("work") : strings.t("break")
        onPressed: function(mouseButton) { root.popupOpen = !root.popupOpen }
    }
    PopupCard {
        anchorItem: root; bar: root.bar; owner: root; open: root.popupOpen
        contentWidth: fittedContentWidth(Style.space(280))
        contentHeight: fittedContentHeight(column.implicitHeight)
        Column {
            id: column
            width: parent.width
            spacing: Style.space(8)
            Item {
                width: parent.width
                height: Style.space(180)
                Canvas {
                    id: ring
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height)
                    height: width
                    property real progress: Math.max(0, Math.min(1, root.remaining / root.cycleDuration))
                    property color ringColor: Commons.Color.popups.text
                    onProgressChanged: requestPaint()
                    onRingColorChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        var lineWidth = Style.space(8)
                        var radius = (width - lineWidth) / 2
                        ctx.lineWidth = lineWidth
                        ctx.strokeStyle = Qt.rgba(ringColor.r, ringColor.g, ringColor.b, 0.2)
                        ctx.beginPath()
                        ctx.arc(width / 2, height / 2, radius, 0, 2 * Math.PI)
                        ctx.stroke()
                        if (progress > 0) {
                            ctx.strokeStyle = ringColor
                            ctx.beginPath()
                            ctx.arc(width / 2, height / 2, radius, -Math.PI / 2, -Math.PI / 2 + progress * 2 * Math.PI)
                            ctx.stroke()
                        }
                    }
                }
                Column {
                    anchors.centerIn: parent
                    spacing: Style.space(4)
                    Text { anchors.horizontalCenter: parent.horizontalCenter; textFormat: Text.PlainText; text: root.working ? strings.t("work") : strings.t("break"); color: Commons.Color.popups.text; font.family: Style.font.family; font.pixelSize: Style.font.subtitle }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; textFormat: Text.PlainText; text: root.clockText(); color: Commons.Color.popups.text; font.family: Style.font.family; font.pixelSize: Style.font.subtitle }
                }
            }
            Row {
                spacing: 8
                Controls.Button { text: root.running ? strings.t("pause") : strings.t("start"); onClicked: root.toggleTimer() }
                Controls.Button { text: strings.t("reset"); onClicked: root.resetTimer() }
            }
            Row {
                spacing: 8
                Text { textFormat: Text.PlainText; text: strings.t("workMinutes"); color: Commons.Color.popups.text; anchors.verticalCenter: parent.verticalCenter }
                Controls.SpinBox { from: 1; to: 999; value: root.workMinutes; editable: true; onValueModified: root.workMinutes = value }
            }
            Row {
                spacing: 8
                Text { textFormat: Text.PlainText; text: strings.t("breakMinutes"); color: Commons.Color.popups.text; anchors.verticalCenter: parent.verticalCenter }
                Controls.SpinBox { from: 1; to: 999; value: root.breakMinutes; editable: true; onValueModified: root.breakMinutes = value }
            }
        }
    }
}
