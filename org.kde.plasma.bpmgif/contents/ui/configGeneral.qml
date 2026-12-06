import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property alias cfg_gifSource: gifPathField.text
    property alias cfg_baseGifBpm: baseBpmSpin.value
    property alias cfg_fallbackBpm: fallbackBpmSpin.value
    property alias cfg_pauseWhenStopped: pauseCheck.checked

    RowLayout {
        Kirigami.FormData.label: "GIF File:"
        QQC2.TextField {
            id: gifPathField
            placeholderText: "/path/to/animation.gif"
            Layout.fillWidth: true
        }
        QQC2.Button {
            text: "Browse..."
            onClicked: fileDialog.open()
        }
    }

    QQC2.SpinBox {
        id: baseBpmSpin
        Kirigami.FormData.label: "GIF Native BPM:"
        from: 20
        to: 300
        stepSize: 1
    }

    QQC2.SpinBox {
        id: fallbackBpmSpin
        Kirigami.FormData.label: "Fallback Track BPM:"
        from: 20
        to: 300
        stepSize: 1
    }

    QQC2.CheckBox {
        id: pauseCheck
        Kirigami.FormData.label: "Behavior:"
        text: "Pause GIF when music is paused"
    }

    FileDialog {
        id: fileDialog
        title: "Select an animated GIF"
        nameFilters: ["Animated GIF (*.gif)", "All files (*)"]
        onAccepted: {
            gifPathField.text = selectedFile
        }
    }
}