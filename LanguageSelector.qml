import QtQuick
import QtQuick.Controls

ComboBox {
    id: root

    property var translator
    property var themeManager

    width: 128
    height: 36
    model: translator ? translator.availableLanguages : []
    currentIndex: translator ? translator.availableLanguages.indexOf(translator.language) : 0

    onActivated: (index) => {
        if (!translator)
            return
        translator.load(model[index])
    }

    Connections {
        target: root.translator
        function onLanguageChanged() {
            if (!root.translator)
                return
            root.currentIndex = root.translator.availableLanguages.indexOf(root.translator.language)
        }
    }

    background: Rectangle {
        color: root.themeManager ? root.themeManager.inputBackgroundColor : "#ffffff"
        border.color: root.themeManager ? root.themeManager.inputBorderColor : "#aaaaaa"
        border.width: 1
        radius: 8
    }

    contentItem: Text {
        leftPadding: root.translator && root.translator.isRtl ? 26 : 10
        rightPadding: root.translator && root.translator.isRtl ? 10 : 26
        text: root.displayText
        color: root.themeManager ? root.themeManager.primaryTextColor : "#212121"
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignLeft
    }

    indicator: Text {
        x: root.translator && root.translator.isRtl ? 8 : root.width - width - 8
        y: root.topPadding + (root.availableHeight - height) / 2
        text: "🌐"
        font.pixelSize: 14
    }

    // چون در پایین صفحه است، لیست را به سمت بالا باز کن
    popup.y: -popup.implicitHeight
    popup.width: root.width
}
