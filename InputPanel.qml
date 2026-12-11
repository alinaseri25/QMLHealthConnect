import QtQuick
import QtQuick.Controls

Rectangle {
    id: root

    property bool expanded: false

    // ✅ FIX: استفاده از required برای اطمینان از ارسال themeManager
    required property var themeManager
    required property var translator

    // ── Properties عمومی ──
    property bool  periodActive:        false
    property int   selectedFlowLevel:   0        // پیش‌فرض: متوسط

    // Signals برای ارسال داده
    signal heightSubmitted(double value)
    signal weightSubmitted(double value)
    signal bloodPressureSubmitted(int systolic, int diastolic)
    signal heartRateSubmitted(double bpm)
    signal bloodGlucoseSubmitted(double glucoseMgDl, int specimenSource, int mealType, int relationToMeal)
    signal oxygenSaturationSubmitted(double value)
    signal menstruationFlowSubmitted(int flowLevel)
    signal menstruationPeriodEndRequested()

    // ── بازه زمانی ──
    signal dateRangePickerRequested(string target, var initialDate)

    property var fromDateTime: {
        var d = new Date()
        d.setMonth(d.getMonth() - 1)
        return d
    }
    property var toDateTime: new Date()
    property string _activeDateTarget: "from"

    function applySelectedDate(selectedDate) {
        if (_activeDateTarget === "from") {
            fromDateTime = selectedDate
            fromLabel.text = Qt.formatDateTime(selectedDate, "yyyy/MM/dd  HH:mm:ss")
        } else {
            toDateTime = selectedDate
            toLabel.text = Qt.formatDateTime(selectedDate, "yyyy/MM/dd  HH:mm:ss")
        }
    }

    function parseDateTime(text) {
        var regex = /^(\d{4})\/(\d{2})\/(\d{2})\s+(\d{2}):(\d{2}):(\d{2})$/
        var match = text.match(regex)
        if (!match) return new Date()
        return new Date(parseInt(match[1]), parseInt(match[2])-1,
                        parseInt(match[3]), parseInt(match[4]), parseInt(match[5]), parseInt(match[6]))
    }

    function formatDate(d) {
        if (!d || !(d instanceof Date) || isNaN(d.getTime())) {
            return Qt.formatDateTime(new Date(), "yyyy/MM/dd  hh:mm:ss")
        }
        return Qt.formatDateTime(d, "yyyy/MM/dd  hh:mm:ss")
    }

    function getFromDate() { return parseDateTime(fromLabel.text) }
    function getToDate()   { return parseDateTime(toLabel.text)   }

    // مدل سطوح خونریزی با برچسب‌های ترجمه‌شده
    function flowLevelModel() {
        return [
            { label: root.translator.t("input.menstruation.light"),  level: 1,
              activeBack: "#F8BBD0", activeBorder: "#F48FB1", activeText: "#880E4F" },
            { label: root.translator.t("input.menstruation.medium"), level: 2,
              activeBack: "#F48FB1", activeBorder: "#E91E8C", activeText: "#880E4F" },
            { label: root.translator.t("input.menstruation.heavy"),  level: 3,
              activeBack: "#E91E63", activeBorder: "#C2185B", activeText: "#FFFFFF" }
        ]
    }

    // Properties برای نمایش وضعیت
    property alias heightStatusText: heightStatus.text
    property alias heightStatusColor: heightStatus.color
    property alias weightStatusText: weightStatus.text
    property alias weightStatusColor: weightStatus.color
    property alias bpStatusText: bpStatus.text
    property alias bpStatusColor: bpStatus.color
    property alias heartRateStatusText: heartRateStatus.text
    property alias heartRateStatusColor: heartRateStatus.color
    property alias bloodGlucoseStatusText: bloodGlucoseStatus.text
    property alias bloodGlucoseStatusColor: bloodGlucoseStatus.color
    property alias oxygenSaturationStatusText: oxygenSaturationStatus.text
    property alias oxygenSaturationStatusColor: oxygenSaturationStatus.color
    property alias menstruationStatusText: menstruationStatus.text
    property alias menstruationStatusColor: menstruationStatus.color
    property alias periodEndStatusText: periodEndStatus.text
    property alias periodEndStatusColor: periodEndStatus.color


    width: expanded ? (parent.width / 3) : 0

    // ✅ FIX: اطمینان از استفاده درست از themeManager
    color: root.themeManager.surfaceColor
    border.color: root.themeManager.panelBorderColor
    border.width: expanded ? 1 : 0
    clip: true

    Behavior on width {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Behavior on border.color { ColorAnimation { duration: 300 } }

    ScrollView {
        anchors.fill: parent
        visible: expanded
        clip: true

        background: Rectangle {
            color: root.themeManager.cardColor
        }

        ScrollBar.vertical.policy: ScrollBar.AsNeeded
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        Column {
            width: root.width - 20
            spacing: 20
            padding: 15

            // ===== بخش بازه زمانی خواندن داده =====
            Column {
                width: parent.width
                spacing: 8

                Text {
                    text: root.translator.t("input.range.title")
                    font.pixelSize: 16
                    font.bold: true
                    color: root.themeManager.primaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                // ─── از ───
                Text {
                    text: root.translator.t("input.range.from")
                    font.pixelSize: 12
                    color: root.themeManager.secondaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                Rectangle {
                    width: parent.width
                    height: 44
                    radius: 6
                    color: root.themeManager.inputBackgroundColor
                    border.color: fromHover.containsMouse
                                  ? root.themeManager.accentColor
                                  : root.themeManager.inputBorderColor
                    border.width: 1

                    Behavior on color       { ColorAnimation { duration: 200 } }
                    Behavior on border.color { ColorAnimation { duration: 200 } }

                    Row {
                        anchors.centerIn: parent   // ✅ Row وسط Rectangle قرار می‌گیره
                        spacing: 7

                        Text {
                            text: "📅"
                            font.pixelSize: 16
                            verticalAlignment: Text.AlignVCenter

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.fromDateTime = new Date()
                                    fromLabel.text = formatDate(root.fromDateTime)
                                }
                            }
                        }

                        Text {
                            id: fromLabel
                            font.pixelSize: 13
                            color: root.themeManager.primaryTextColor
                            text : formatDate(root.fromDateTime)
                            Behavior on color { ColorAnimation { duration: 300 } }
                            verticalAlignment: Text.AlignVCenter

                            MouseArea {
                                id: fromHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root._activeDateTarget = "from"
                                    root.dateRangePickerRequested("from", root.fromDateTime)
                                }
                            }
                        }
                    }
                }

                // ─── تا ───
                Text {
                    text: root.translator.t("input.range.to")
                    font.pixelSize: 12
                    color: root.themeManager.secondaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                Rectangle {
                    width: parent.width
                    height: 44
                    radius: 6
                    color: root.themeManager.inputBackgroundColor
                    border.color: toHover.containsMouse
                                  ? root.themeManager.accentColor
                                  : root.themeManager.inputBorderColor
                    border.width: 1

                    Behavior on color       { ColorAnimation { duration: 200 } }
                    Behavior on border.color { ColorAnimation { duration: 200 } }

                    Row {
                        anchors.centerIn: parent   // ✅ Row وسط Rectangle قرار می‌گیره
                        spacing: 7

                        Text {
                            text: "📅"
                            font.pixelSize: 16
                            verticalAlignment: Text.AlignVCenter

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.toDateTime = new Date()
                                    toLabel.text = formatDate(root.toDateTime)
                                }
                            }
                        }

                        Text {
                            id: toLabel
                            font.pixelSize: 13
                            text: formatDate(root.toDateTime)
                            color: root.themeManager.primaryTextColor
                            Behavior on color { ColorAnimation { duration: 300 } }
                            verticalAlignment: Text.AlignVCenter

                            MouseArea {
                                id: toHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root._activeDateTarget = "to"
                                    root.dateRangePickerRequested("to", root.toDateTime)
                                }
                            }
                        }
                    }

                }
            }

            Divider {
                themeManager: root.themeManager
            }

            // ===== بخش وزن =====
            Column {
                width: parent.width
                spacing: 10

                Text {
                    text: root.translator.t("input.weight.title")
                    font.pixelSize: 16
                    font.bold: true
                    color: root.themeManager.primaryTextColor

                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                TextField {
                    id: weightInput
                    width: parent.width
                    placeholderText: root.translator.t("input.weight.placeholder")
                    placeholderTextColor: root.themeManager.inputPlaceholderColor

                    background: Rectangle {
                        color:  root.themeManager.inputBackgroundColor
                        border.color: root.themeManager.inputBorderColor
                        border.width: 1
                        radius: 4

                        Behavior on color { ColorAnimation { duration: 300 } }
                        Behavior on border.color { ColorAnimation { duration: 300 } }
                    }

                    color: root.themeManager.primaryTextColor

                    Behavior on color { ColorAnimation { duration: 300 } }
                    KeyNavigation.tab: weightRegister
                }

                CButton {
                    id: weightRegister
                    text: root.translator.t("input.weight.button")
                    width: parent.width
                    height: 40
                    themeManager: root.themeManager  // ✅ ارسال theme به دکمه

                    onClicked: {
                        let value = parseFloat(weightInput.text)
                        if (!isNaN(value) && value > 0) {
                            root.weightSubmitted(value)
                        } else {
                            weightStatus.text = root.translator.t("input.invalid")
                            weightStatus.color = "red"
                        }
                        weightInput.text = ""
                    }
                    KeyNavigation.tab: systolicInput
                }

                Text {
                    id: weightStatus
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "gray"
                }
            }

            Divider {
                themeManager: root.themeManager
            }

            // ===== بخش فشار خون =====
            Column {
                width: parent.width
                spacing: 10

                Text {
                    text: root.translator.t("input.bp.title")
                    font.pixelSize: 16
                    font.bold: true
                    color: root.themeManager.primaryTextColor

                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                Row {
                    width: parent.width
                    spacing: 10

                    TextField {
                        id: diastolicInput
                        width: (parent.width - 10) / 2
                        placeholderText: root.translator.t("input.bp.diastolicPlaceholder")
                        placeholderTextColor: root.themeManager.inputPlaceholderColor

                        background: Rectangle {
                            color: root.themeManager.inputBackgroundColor
                            border.color: root.themeManager.inputBorderColor
                            border.width: 2
                            radius: 4

                            Behavior on color { ColorAnimation { duration: 300 } }
                            Behavior on border.color { ColorAnimation { duration: 300 } }
                        }

                        color: root.themeManager.primaryTextColor

                        Behavior on color { ColorAnimation { duration: 300 } }
                        KeyNavigation.tab: persureRegister
                    }

                    TextField {
                        id: systolicInput
                        width: (parent.width - 10) / 2
                        placeholderText: root.translator.t("input.bp.systolicPlaceholder")
                        placeholderTextColor: root.themeManager.inputPlaceholderColor

                        background: Rectangle {
                            color: root.themeManager.inputBackgroundColor
                            border.color: root.themeManager.inputBorderColor
                            border.width: 2
                            radius: 4

                            Behavior on color { ColorAnimation { duration: 300 } }
                            Behavior on border.color { ColorAnimation { duration: 300 } }
                        }

                        color: root.themeManager.primaryTextColor

                        Behavior on color { ColorAnimation { duration: 300 } }
                        KeyNavigation.tab: diastolicInput
                    }
                }

                CButton {
                    id: persureRegister
                    text: root.translator.t("input.bp.button")
                    width: parent.width
                    height: 40
                    themeManager: root.themeManager  // ✅ ارسال theme به دکمه

                    onClicked: {
                        let sys = parseInt(systolicInput.text)
                        let dia = parseInt(diastolicInput.text)

                        if (!isNaN(sys) && !isNaN(dia) && sys > 0 && dia > 0) {
                            root.bloodPressureSubmitted(sys, dia)
                        } else {
                            bpStatus.text = root.translator.t("input.bp.invalid")
                            bpStatus.color = "red"
                        }
                        systolicInput.text = ""
                        diastolicInput.text = ""
                    }
                }

                Text {
                    id: bpStatus
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "gray"
                }
            }

            Divider {
                themeManager: root.themeManager
            }

            // ── بخش قاعدگی ──
            Column {
                width: parent.width
                spacing: 12

                // ── هدر بخش ──
                Text {
                    width: parent.width
                    text: root.translator.t("input.menstruation.title")
                    font.pixelSize: 15
                    font.bold: true
                    font.family: "Vazir"
                    color: root.themeManager.primaryTextColor
                    horizontalAlignment: Text.AlignLeft
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                // ── نشانگر وضعیت دوره ──
                Rectangle {
                    width: parent.width
                    height: 32
                    radius: 8
                    color: root.periodActive
                           ? Qt.rgba(0.85, 0.1, 0.3, 0.15)
                           : Qt.rgba(0.5, 0.5, 0.5, 0.1)
                    Behavior on color { ColorAnimation { duration: 300 } }

                    Text {
                        anchors.centerIn: parent
                        text: root.periodActive
                              ? root.translator.t("input.menstruation.active")
                              : root.translator.t("input.menstruation.inactive")
                        font.pixelSize: 13
                        font.family: "Vazir"
                        color: root.periodActive
                               ? "#D81B60"
                               : root.themeManager.secondaryTextColor
                        Behavior on color { ColorAnimation { duration: 300 } }
                    }
                }

                // ── انتخاب سطح خونریزی ──
                Text {
                    width: parent.width
                    text: root.translator.t("input.menstruation.flowLabel")
                    font.pixelSize: 13
                    font.family: "Vazir"
                    color: root.themeManager.secondaryTextColor
                    horizontalAlignment: Text.AlignLeft
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                Row {
                    width: parent.width
                    spacing: 8

                    Repeater {
                        model: root.flowLevelModel()

                        delegate: Rectangle {
                            width: (parent.width - 16) / 3
                            height: 36
                            radius: 8
                            color: root.selectedFlowLevel === modelData.level
                                   ? modelData.activeBack
                                   : Qt.rgba(0.5, 0.5, 0.5, 0.08)
                            border.color: root.selectedFlowLevel === modelData.level
                                          ? modelData.activeBorder
                                          : root.themeManager.dividerColor
                            border.width: root.selectedFlowLevel === modelData.level ? 2 : 1

                            Behavior on color        { ColorAnimation { duration: 150 } }
                            Behavior on border.color { ColorAnimation { duration: 150 } }

                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: 13
                                font.family: "Vazir"
                                font.bold: root.selectedFlowLevel === modelData.level
                                color: root.selectedFlowLevel === modelData.level
                                       ? modelData.activeText
                                       : root.themeManager.secondaryTextColor
                                Behavior on color { ColorAnimation { duration: 150 } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.selectedFlowLevel = modelData.level
                            }
                        }
                    }
                }

                // ── دکمه ثبت خونریزی ──
                CButton {
                    width: parent.width
                    height: 42
                    text: root.translator.t("input.menstruation.submit")
                    themeManager: root.themeManager
                    textColor: "white"
                    enabled: root.selectedFlowLevel >= 1
                    opacity: root.selectedFlowLevel >= 1 ? 1.0 : 0.5
                    Behavior on opacity { NumberAnimation { duration: 150 } }

                    onClicked: {
                        if (root.selectedFlowLevel < 1) return
                        let value = root.selectedFlowLevel
                        root.menstruationFlowSubmitted(value)
                        root.selectedFlowLevel = 1
                    }
                }

                // ── وضعیت ثبت خونریزی ──
                Text {
                    id: menstruationStatus
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "gray"
                }

                // ── جداکننده بین دو بخش ──
                Rectangle {
                    width: parent.width
                    height: root.periodActive ? 1 : 0
                    color: root.themeManager.dividerColor
                    visible: root.periodActive
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                // ── تاریخ پایان دوره (فقط وقتی دوره فعاله) ──
                Text {
                    width: parent.width
                    height: root.periodActive ? implicitHeight : 0
                    visible: root.periodActive
                    text: root.translator.t("input.menstruation.endDateLabel")
                    font.pixelSize: 13
                    font.family: "Vazir"
                    color: root.themeManager.secondaryTextColor
                    horizontalAlignment: Text.AlignLeft
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                // ── دکمه پایان دوره ──
                Rectangle {
                    width: parent.width
                    height: root.periodActive ? 50 : 0
                    clip: true
                    color: "transparent"
                    Behavior on height { NumberAnimation { duration: 200 } }

                    CButton {
                        width: parent.width
                        height: 42
                        text: root.translator.t("input.menstruation.endPeriod")
                        themeManager: root.themeManager
                        textColor: "white"
                        onClicked: {
                            root.menstruationPeriodEndRequested()
                        }
                    }
                }

                // ── وضعیت پایان دوره ──
                Text {
                    id: periodEndStatus
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "gray"
                }
            }

            Divider {
                themeManager: root.themeManager
            }

            // ===== بخش قند خون =====
            Column {
                width: parent.width
                spacing: 10

                Text {
                    text: root.translator.t("input.glucose.title")
                    font.pixelSize: 16
                    font.bold: true
                    color: root.themeManager.primaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                TextField {
                    id: bloodGlucoseInput
                    width: parent.width
                    placeholderText: root.translator.t("input.glucose.placeholder")
                    placeholderTextColor: root.themeManager.inputPlaceholderColor

                    background: Rectangle {
                        color: root.themeManager.inputBackgroundColor
                        border.color: root.themeManager.inputBorderColor
                        border.width: 1
                        radius: 4
                        Behavior on color { ColorAnimation { duration: 300 } }
                        Behavior on border.color { ColorAnimation { duration: 300 } }
                    }

                    color: root.themeManager.primaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                    KeyNavigation.tab: specimenSourceCombo
                }

                // نوع نمونه
                Text {
                    text: root.translator.t("input.glucose.specimenLabel")
                    font.pixelSize: 14
                    color: root.themeManager.secondaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                ComboBox {
                    id: specimenSourceCombo
                    width: parent.width
                    model: root.translator.list("input.glucose.specimens")

                    // مقدار پیش‌فرض
                    currentIndex: 0

                    background: Rectangle {
                        color: root.themeManager.inputBackgroundColor
                        border.color: root.themeManager.inputBorderColor
                        border.width: 1
                        radius: 4
                        Behavior on color { ColorAnimation { duration: 300 } }
                        Behavior on border.color { ColorAnimation { duration: 300 } }
                    }

                    contentItem: Text {
                        text: specimenSourceCombo.displayText
                        font.pixelSize: 14
                        color: root.themeManager.primaryTextColor
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: root.translator.isRtl ? 30 : 0
                        rightPadding: root.translator.isRtl ? 0 : 30
                        Behavior on color { ColorAnimation { duration: 300 } }
                    }

                    KeyNavigation.tab: mealTypeCombo
                }

                // نوع وعده غذایی
                Text {
                    text: root.translator.t("input.glucose.mealLabel")
                    font.pixelSize: 14
                    color: root.themeManager.secondaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                ComboBox {
                    id: mealTypeCombo
                    width: parent.width
                    model: root.translator.list("input.glucose.meals")

                    currentIndex: 0

                    background: Rectangle {
                        color: root.themeManager.inputBackgroundColor
                        border.color: root.themeManager.inputBorderColor
                        border.width: 1
                        radius: 4
                        Behavior on color { ColorAnimation { duration: 300 } }
                        Behavior on border.color { ColorAnimation { duration: 300 } }
                    }

                    contentItem: Text {
                        text: mealTypeCombo.displayText
                        font.pixelSize: 14
                        color: root.themeManager.primaryTextColor
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: root.translator.isRtl ? 30 : 0
                        rightPadding: root.translator.isRtl ? 0 : 30
                        Behavior on color { ColorAnimation { duration: 300 } }
                    }

                    KeyNavigation.tab: relationToMealCombo
                }

                // زمان‌بندی نسبت به وعده
                Text {
                    text: root.translator.t("input.glucose.relationLabel")
                    font.pixelSize: 14
                    color: root.themeManager.secondaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                ComboBox {
                    id: relationToMealCombo
                    width: parent.width
                    model: root.translator.list("input.glucose.relations")

                    currentIndex: 0

                    background: Rectangle {
                        color: root.themeManager.inputBackgroundColor
                        border.color: root.themeManager.inputBorderColor
                        border.width: 1
                        radius: 4
                        Behavior on color { ColorAnimation { duration: 300 } }
                        Behavior on border.color { ColorAnimation { duration: 300 } }
                    }

                    contentItem: Text {
                        text: relationToMealCombo.displayText
                        font.pixelSize: 14
                        color: root.themeManager.primaryTextColor
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: root.translator.isRtl ? 30 : 0
                        rightPadding: root.translator.isRtl ? 0 : 30
                        Behavior on color { ColorAnimation { duration: 300 } }
                    }

                    KeyNavigation.tab: bloodGlucoseRegister
                }

                CButton {
                    id: bloodGlucoseRegister
                    text: root.translator.t("input.glucose.button")
                    width: parent.width
                    height: 40
                    themeManager: root.themeManager

                    onClicked: {
                        let value = parseFloat(bloodGlucoseInput.text)
                        if (!isNaN(value) && value > 0 && value < 600) {
                            // تبدیل index به مقدار واقعی
                            let specimenMap = [1, 2, 3, 4, 5, 6, 7, 8] // مطابق Android Health Connect
                            let mealMap = [0, 1, 2, 3, 4] // UNKNOWN=0, BREAKFAST=1, ...
                            let relationMap = [0, 1, 2, 3, 4, 5, 6, 7] // GENERAL=0, FASTING=1, ...

                            root.bloodGlucoseSubmitted(
                                        value,
                                        specimenMap[specimenSourceCombo.currentIndex],
                                        mealMap[mealTypeCombo.currentIndex],
                                        relationMap[relationToMealCombo.currentIndex]
                                        )
                        } else {
                            bloodGlucoseStatus.text = root.translator.t("input.glucose.invalid")
                            bloodGlucoseStatus.color = "red"
                        }
                        bloodGlucoseInput.text = ""
                        specimenSourceCombo.currentIndex = 0
                        mealTypeCombo.currentIndex = 0
                        relationToMealCombo.currentIndex = 0
                    }
                }

                Text {
                    id: bloodGlucoseStatus
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "gray"
                }
            }

            Divider {
                themeManager: root.themeManager
            }

            // ===== بخش ضربان قلب =====
            Column {
                width: parent.width
                spacing: 10

                Text {
                    text: root.translator.t("input.heart.title")
                    font.pixelSize: 16
                    font.bold: true
                    color: root.themeManager.primaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                TextField {
                    id: heartRateInput
                    width: parent.width
                    placeholderText: root.translator.t("input.heart.placeholder")
                    placeholderTextColor: root.themeManager.inputPlaceholderColor

                    background: Rectangle {
                        color: root.themeManager.inputBackgroundColor
                        border.color: root.themeManager.inputBorderColor
                        border.width: 1
                        radius: 4
                        Behavior on color { ColorAnimation { duration: 300 } }
                        Behavior on border.color { ColorAnimation { duration: 300 } }
                    }

                    color: root.themeManager.primaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                    KeyNavigation.tab: heartRateRegister
                }

                CButton {
                    id: heartRateRegister
                    text: root.translator.t("input.heart.button")
                    width: parent.width
                    height: 40
                    themeManager: root.themeManager

                    onClicked: {
                        let value = parseFloat(heartRateInput.text)
                        if (!isNaN(value) && value > 0 && value < 300) {
                            root.heartRateSubmitted(value)
                        } else {
                            heartRateStatus.text = root.translator.t("input.heart.invalid")
                            heartRateStatus.color = "red"
                        }
                        heartRateInput.text = ""
                    }
                    KeyNavigation.tab: bloodGlucoseInput
                }

                Text {
                    id: heartRateStatus
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "gray"
                }
            }

            Divider {
                themeManager: root.themeManager
            }

            // ===== بخش اشباع اکسیژن خون (SpO₂) =====
            Column {
                width: parent.width
                spacing: 10

                Text {
                    text: root.translator.t("input.spo2.title")
                    font.pixelSize: 16
                    font.bold: true
                    color: root.themeManager.primaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                TextField {
                    id: oxygenSaturationInput
                    width: parent.width
                    placeholderText: root.translator.t("input.spo2.placeholder")
                    placeholderTextColor: root.themeManager.inputPlaceholderColor

                    background: Rectangle {
                        color: root.themeManager.inputBackgroundColor
                        border.color: root.themeManager.inputBorderColor
                        border.width: 1
                        radius: 4
                        Behavior on color { ColorAnimation { duration: 300 } }
                        Behavior on border.color { ColorAnimation { duration: 300 } }
                    }

                    color: root.themeManager.primaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                    KeyNavigation.tab: oxygenSaturationRegister

                    // اعتبارسنجی ورودی: فقط اعداد و نقطه
                    validator: RegularExpressionValidator {
                        regularExpression: /^(100(\.0{1,2})?|[1-9]?\d(\.\d{1,2})?)$/
                    }
                }

                // راهنما برای محدوده طبیعی
                Text {
                    text: root.translator.t("input.spo2.normalRange")
                    font.pixelSize: 12
                    color: root.themeManager.secondaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                CButton {
                    id: oxygenSaturationRegister
                    text: root.translator.t("input.spo2.button")
                    width: parent.width
                    height: 40
                    themeManager: root.themeManager

                    onClicked: {
                        let value = parseFloat(oxygenSaturationInput.text)

                        // اعتبارسنجی دقیق
                        if (!isNaN(value) && value >= 0 && value <= 100) {
                            root.oxygenSaturationSubmitted(value)
                            oxygenSaturationInput.text = ""

                            // پیام هشدار برای مقادیر غیرطبیعی
                            if (value < 90) {
                                oxygenSaturationStatus.text = root.translator.t("input.spo2.warnLow")
                                oxygenSaturationStatus.color = "red"
                            } else if (value < 95) {
                                oxygenSaturationStatus.text = root.translator.t("input.spo2.warnMedium")
                                oxygenSaturationStatus.color = "orange"
                            }
                        } else {
                            oxygenSaturationStatus.text = root.translator.t("input.spo2.invalid")
                            oxygenSaturationStatus.color = "red"
                        }
                    }

                    // کلید Enter برای ثبت سریع
                    Keys.onReturnPressed: clicked()
                    Keys.onEnterPressed: clicked()
                }

                Text {
                    id: oxygenSaturationStatus
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "gray"
                }

                // اطلاعات اضافی
                Rectangle {
                    width: parent.width
                    height: infoColumn.height + 16
                    color: root.themeManager.infoBoxColor || Qt.rgba(0.5, 0.7, 1.0, 0.1)
                    radius: 6
                    border.color: root.themeManager.infoBorderColor || Qt.rgba(0.3, 0.5, 0.8, 0.3)
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 300 } }
                    Behavior on border.color { ColorAnimation { duration: 300 } }

                    Column {
                        id: infoColumn
                        anchors.centerIn: parent
                        width: parent.width - 16
                        spacing: 4

                        Text {
                            text: root.translator.t("input.spo2.helpTitle")
                            font.pixelSize: 11
                            font.bold: true
                            color: root.themeManager.primaryTextColor
                            Behavior on color { ColorAnimation { duration: 300 } }
                        }

                        Text {
                            text: root.translator.t("input.spo2.help1")
                            font.pixelSize: 10
                            color: root.themeManager.secondaryTextColor
                            Behavior on color { ColorAnimation { duration: 300 } }
                        }

                        Text {
                            text: root.translator.t("input.spo2.help2")
                            font.pixelSize: 10
                            color: root.themeManager.secondaryTextColor
                            Behavior on color { ColorAnimation { duration: 300 } }
                        }

                        Text {
                            text: root.translator.t("input.spo2.help3")
                            font.pixelSize: 10
                            color: root.themeManager.secondaryTextColor
                            Behavior on color { ColorAnimation { duration: 300 } }
                        }
                    }
                }
            }

            Divider {
                themeManager: root.themeManager
            }

            // ===== بخش قد =====
            Column {
                width: parent.width
                spacing: 10

                Text {
                    text: root.translator.t("input.height.title")
                    font.pixelSize: 16
                    font.bold: true
                    color: root.themeManager.primaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }
                }

                TextField {
                    id: heightInput
                    width: parent.width
                    placeholderText: root.translator.t("input.height.placeholder")
                    placeholderTextColor: root.themeManager.inputPlaceholderColor

                    background: Rectangle {
                        color: root.themeManager.inputBackgroundColor
                        border.color: root.themeManager.inputBorderColor
                        border.width: 1
                        radius: 4

                        Behavior on color { ColorAnimation { duration: 300 } }
                        Behavior on border.color { ColorAnimation { duration: 300 } }
                    }

                    color: root.themeManager.primaryTextColor
                    Behavior on color { ColorAnimation { duration: 300 } }

                    KeyNavigation.tab: heightRegister
                }

                CButton {
                    id: heightRegister
                    text: root.translator.t("input.height.button")
                    width: parent.width
                    height: 40
                    themeManager: root.themeManager  // ✅ ارسال theme به دکمه

                    onClicked: {
                        let value = parseFloat(heightInput.text)
                        if (!isNaN(value) && value > 0) {
                            root.heightSubmitted(value)
                        } else {
                            heightStatus.text = root.translator.t("input.invalid")
                            heightStatus.color = "red"
                        }
                        heightInput.text = ""
                    }

                    KeyNavigation.tab: weightInput
                }

                Text {
                    id: heightStatus
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 11
                    color: "gray"
                }
            }

            Divider {
                themeManager: root.themeManager
            }
        }
    }

}
