import QtQuick

CButton {
    id: root

    property bool panelExpanded: true
    property bool isRtl: false
    text: root.isRtl ? (panelExpanded ? "◀" : "▶")
                     : (panelExpanded ? "▶" : "◀")
    width: 30
    height: 30
    signal togglePanel()

    onClicked: {
        togglePanel()
    }
}
