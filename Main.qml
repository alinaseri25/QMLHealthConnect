import QtQuick
import QtQuick.Controls

Rectangle {
    id: mainView
    width: 640
    height: 480

    // ===== ThemeManager =====
    ThemeManager {
        id: appTheme
    }

    // ===== Translator (i18n) =====
    Translator {
        id: appTranslator
        backend: myBackend
    }

    // آینه‌سازی کل چیدمان بر اساس جهت زبان (RTL/LTR)
    LayoutMirroring.enabled: appTranslator.isRtl
    LayoutMirroring.childrenInherit: true

    color: appTheme.backgroundColor  // ✅ از instance استفاده کنید نه Singleton

    Behavior on color {
        ColorAnimation { duration: 300 }
    }

    property int statusResetDelay: 7000
    property int updateInterval: 10

    // ===== Signals =====
    signal updateSignal(bool height,bool weight,bool bp,bool bg,bool hr,bool oxygenSaturation,date startFrom,date endTo)
    signal exportSignal(bool height,bool weight,bool bp,bool bg,bool hr,bool oxygenSaturation)
    signal setHeight(double value,date dt)
    signal setWeight(double value,date dt)
    signal setBloodPressure(int systolic, int diastolic,date dt)
    signal setHeartRate(double bpm,date dt)
    signal setBloodGlucose(double glucoseMgDl, int specimenSource, int mealType, int relationToMeal,date dt)
    signal setOxygenSaturation(double value,date dt)
    signal setMenstruationFlow(int flowLevel,date dt)
    signal setMenstruationPeriodEnd(date dt)

    // ✅ یک tooltip سراسری برای کل برنامه
    GenericTooltip {
        id: globalTooltip
        z: 10000
        parent: mainView  // مهم: parent باید root باشه
        themeManager: appTheme
    }

    // ===== نمودار اصلی =====
    HealthChartView {
        id: chartView
        themeManager: appTheme
        translator: appTranslator

        anchors.left: parent.left
        //anchors.right: parent.right
        anchors.right: inputPanel.left
        anchors.bottom: parent.bottom
        anchors.top: controlButtons.bottom
        anchors.topMargin: 5  // فاصله کمی از پایین دکمه‌ها
        z: 0

        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }

    // ✅ ناحیه تعامل روی خود چارت
    ChartInteractionZone {
        id: chartInteractionZone
        x: chartView.x + chartView.plotArea.x
        y: chartView.y + chartView.plotArea.y
        width: chartView.plotArea.width
        height: chartView.plotArea.height
        z: 5  // بالاتر از همه چیز

        xAxis: chartView.xAxis
        yAxes: [
            chartView.heightAxis,
            chartView.weightAxis,
            chartView.bpAxis,
            chartView.hrAxis,
            chartView.bgAxis,
            chartView.spo2Axis
        ]
        chartView: chartView
        tooltipEnabled: true
        translator: appTranslator

        tooltip: globalTooltip
    }

    // ✅ ناحیه محور X (زیر چارت)
    AxisInteractionZone {
        id: xAxisZone
        x: chartView.x + chartView.plotArea.x
        y: chartView.y + chartView.plotArea.y + chartView.plotArea.height
        width: chartView.plotArea.width
        height: 60
        z: 1

        targetAxis: chartView.xAxis
        axisType: "x"
        chartView: chartView
    }

    // ✅ ناحیه تمام محورهای Y (سمت راست چارت)
    // این یک ناحیه واحد برای تمام محورهای Y است
    AxisInteractionZone {
        id: allYAxesZone
        x: chartView.x + chartView.plotArea.x + chartView.plotArea.width
        y: chartView.y + chartView.plotArea.y
        width: 240  // عرض کل فضای محورهای Y
        height: chartView.plotArea.height
        z: 1

        targetAxes: [
            chartView.heightAxis,
            chartView.weightAxis,
            chartView.bpAxis,
            chartView.hrAxis,
            chartView.bgAxis,
            chartView.spo2Axis
        ]
        axisType: "y"
        chartView: chartView
    }

    // ===== دکمه‌های کنترل نمودار =====
    ChartControlButtons {
        id: controlButtons
        themeManager: appTheme
        translator: appTranslator
        x: 0
        y: 0
        height: 50
        width: parent.width
        z: 1

        chartView: chartView

        heightSeries: chartView.heightSeries
        weightSeries: chartView.weightSeries
        bpSystolicSeries: chartView.bpSystolicSeries
        bpDiastolicSeries: chartView.bpDiastolicSeries
        heartRateSeries: chartView.heartRateSeries
        bloodGlucoseSeries: chartView.bloodGlucoseSeries
        oxygenSaturationSeries: chartView.oxygenSaturationSeries

        onUpdateRequested: {
            loadingOverlay.show()
            startUpdate.restart()
        }
    }

    // ===== دکمه باز/بسته پنل =====
    TogglePanelButton {
        themeManager: appTheme
        id: togglePanelBtn
        panelExpanded: inputPanel.expanded
        isRtl: appTranslator.isRtl
        x: appTranslator.isRtl ? 50 : parent.width - (togglePanelBtn.width + 50)
        y: 10
        z: 3

        onTogglePanel: {
            inputPanel.expanded = !inputPanel.expanded
        }
    }

    property date publicSelectedDateTime: new Date()
    property var _pendingAction: null  // ✅ نگه‌داری موقت action

    DateTimePicker {
        id: dateTimePicker
        themeManager: appTheme
        translator: appTranslator

        onConfirmed: (selectedDateTime) => {
            publicSelectedDateTime = selectedDateTime

            // ✅ اجرای action بعد از تأیید کاربر
            if (_pendingAction) {
                _pendingAction(selectedDateTime)
                _pendingAction = null
            }
        }

        onCancelled: {
            publicSelectedDateTime = new Date()
            _pendingAction = null  // پاکسازی
        }
    }

    // ===== پنل ورودی =====
    InputPanel {
        id: inputPanel
        themeManager: appTheme
        translator: appTranslator
        anchors.right: parent.right
        anchors.top: controlButtons.bottom
        anchors.bottom: parent.bottom

        z: 3

        onDateRangePickerRequested: (target, initialDate) => {
            // تنظیم تاریخ پیش‌فرض datepicker با تاریخ فعلی همان textbox
            dateTimePicker.selectedYear  = initialDate.getFullYear()
            dateTimePicker.selectedMonth = initialDate.getMonth() + 1
            dateTimePicker.selectedDay   = initialDate.getDate()
            dateTimePicker.selectedHour  = initialDate.getHours()
            dateTimePicker.selectedMinute = initialDate.getMinutes()
            dateTimePicker.selectedSecond = initialDate.getSeconds()

            _pendingAction = (dt) => {
                inputPanel.applySelectedDate(dt)
            }
            dateTimePicker.openWithDate(initialDate)
        }

        onHeightSubmitted: (value) => {
                // ذخیره action به صورت closure
                _pendingAction = (dt) => {
                    loadingOverlay.show()
                    mainView.setHeight(value, dt)
                }
                dateTimePicker.openWithDate(new Date(Date.now()))
            }

            onWeightSubmitted: (value) => {
                _pendingAction = (dt) => {
                    loadingOverlay.show()
                    mainView.setWeight(value, dt)
                }
                dateTimePicker.openWithDate(new Date(Date.now()))
            }

            onHeartRateSubmitted: (bpm) => {
                _pendingAction = (dt) => {
                    loadingOverlay.show()
                    mainView.setHeartRate(bpm, dt)
                }
                dateTimePicker.openWithDate(new Date(Date.now()))
            }

            onBloodPressureSubmitted: (sys, dia) => {
                _pendingAction = (dt) => {
                    loadingOverlay.show()
                    mainView.setBloodPressure(sys, dia, dt)
                }
                dateTimePicker.openWithDate(new Date(Date.now()))
            }

            onBloodGlucoseSubmitted: (glucose, specimen, meal, relation) => {
                _pendingAction = (dt) => {
                    loadingOverlay.show()
                    mainView.setBloodGlucose(glucose, specimen, meal, relation, dt)
                }
                dateTimePicker.openWithDate(new Date(Date.now()))
            }

            onOxygenSaturationSubmitted: (value) => {
                _pendingAction = (dt) => {
                    loadingOverlay.show()
                    mainView.setOxygenSaturation(value, dt)
                }
                dateTimePicker.openWithDate(new Date(Date.now()))
            }

            onMenstruationFlowSubmitted: (value) =>{
                _pendingAction = (dt) => {
                    loadingOverlay.show()
                    mainView.setMenstruationFlow(value, dt)
                }
                dateTimePicker.openWithDate(new Date(Date.now()))
            }

            onMenstruationPeriodEndRequested:{
                _pendingAction = (dt) => {
                    loadingOverlay.show()
                    mainView.setMenstruationPeriodEnd(dt)
                }
                dateTimePicker.openWithDate(new Date(Date.now()))
            }
    }

    // ===== دکمه Export =====
    CButton {
        id: exportBtn
        themeManager: appTheme

        text: appTranslator.t("export.button")
        width: 120
        height: 42

        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 16

        z: 3

        // ✅ رنگ متمایز از دکمه‌های عادی (اختیاری)
        bgColor: appTheme.accentColor
        bgPressed: appTheme.accentPressed
        textColor: appTheme.primaryTextColor

        tooltipText: appTranslator.t("export.tooltip")
        tooltipTarget: globalTooltip  // اگه tooltip سراسری داری

        onClicked: {
            exportSignal(chartView.heightAxisVisible,chartView.weightAxisVisible,chartView.bpAxisVisible,chartView.bloodGlucoseAxisVisible,
                          chartView.heartRateAxisVisible,chartView.oxygenSaturationAxisVisible)
        }
    }

    Toast {
        id: exportToast
        themeManager: appTheme
    }

    LoadingOverlay {
        id: loadingOverlay
        themeManager: appTheme
        translator: appTranslator
    }

    // ===== انتخاب زبان (پایین-راست صفحه) =====
    LanguageSelector {
        id: languageSelector
        translator: appTranslator
        themeManager: appTheme
        x: appTranslator.isRtl
           ? Math.min(parent.width - width - 12, inputPanel.x + inputPanel.width + 12)
           : Math.max(12, inputPanel.x - width - 12)
        y: parent.height - height - 12
        z: 6
    }

    // ===== دکمه تغییر تم =====
    ThemeToggle {
        themeManager: appTheme
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 15
        z: 3  // ✅ z-index بالاتر
    }

    Timer{
        id: startUpdate
        interval: mainView.updateInterval
        repeat: false
        onTriggered: {
            mainView.updateSignal(chartView.heightAxisVisible,chartView.weightAxisVisible,chartView.bpAxisVisible,
                                  chartView.bloodGlucoseAxisVisible,chartView.heartRateAxisVisible,chartView.oxygenSaturationAxisVisible,
                                  inputPanel.getFromDate(),inputPanel.getToDate())
        }
    }
    // ===== Timers برای ریست وضعیت =====
    Timer {
        id: heightStatusTimer
        interval: parent.statusResetDelay
        repeat: false
        onTriggered: {
            inputPanel.heightStatusText = ""
            inputPanel.heightStatusColor = "gray"
        }
    }

    Timer {
        id: weightStatusTimer
        interval: parent.statusResetDelay
        repeat: false
        onTriggered: {
            inputPanel.weightStatusText = ""
            inputPanel.weightStatusColor = "gray"
        }
    }

    Timer {
        id: bpStatusTimer
        interval: parent.statusResetDelay
        repeat: false
        onTriggered: {
            inputPanel.bpStatusText = ""
            inputPanel.bpStatusColor = "gray"
        }
    }

    Timer {
        id: heartRateStatusTimer
        interval: parent.statusResetDelay
        repeat: false
        onTriggered: {
            inputPanel.heartRateStatusText = ""
            inputPanel.heartRateStatusColor = "gray"
        }
    }

    Timer {
        id: bloodGlucoseStatusTimer
        interval: parent.statusResetDelay
        repeat: false
        onTriggered: {
            inputPanel.bloodGlucoseStatusText = ""
            inputPanel.bloodGlucoseStatusColor = "gray"
        }
    }

    Timer {
        id: oxygenSaturationTimer
        interval: parent.statusResetDelay
        repeat: false
        onTriggered: {
            inputPanel.oxygenSaturationStatusText = ""
            inputPanel.oxygenSaturationStatusColor = "gray"
        }
    }

    Timer {
        id: menstruationStatusTimer
        interval: parent.statusResetDelay
        repeat: false
        onTriggered: {
            inputPanel.menstruationStatusText  = ""
            inputPanel.menstruationStatusColor = "gray"
        }
    }

    Timer {
        id: periodEndStatusTimer
        interval: parent.statusResetDelay
        repeat: false
        onTriggered: {
            inputPanel.periodEndStatusText  = ""
            inputPanel.periodEndStatusColor = "gray"
        }
    }

    // ===== اتصالات Backend =====
    Component.onCompleted: {
        updateSignal.connect(myBackend.onUpdateRequest)
        exportSignal.connect(myBackend.onExportRequest)
        setHeight.connect(myBackend.writeHeight)
        setWeight.connect(myBackend.writeWeight)
        setBloodPressure.connect(myBackend.writeBloodPressure)
        setHeartRate.connect(myBackend.writeHeartRate)
        setBloodGlucose.connect(myBackend.writeBloodGlucose)
        setOxygenSaturation.connect(myBackend.writeOxygenSaturation)
        setMenstruationFlow.connect(myBackend.writeMenstruationFlow)
        setMenstruationPeriodEnd.connect(myBackend.writeMenstruationPeriod)

        controlButtons.setInitialVisibility(false,true,true,false,true,true)

        myBackend.onQmlReady()
    }

    Connections {
        target: myBackend

        function onPermissionsState(success, message)
        {
            console.log(message)
            exportToast.showMessage(success, message)
        }

        function onExportCompleted(success, message)
        {
            console.log(message)
            exportToast.showMessage(success, message)
        }

        function onHeightWritten(success, message) {
            if (success) {
                inputPanel.heightStatusText = appTranslator.tf("status.heightOk", [message])
                inputPanel.heightStatusColor = "green"
                startUpdate.restart()
            } else {
                inputPanel.heightStatusText = appTranslator.tf("status.error", [message])
                inputPanel.heightStatusColor = "red"
                loadingOverlay.hide()
            }
            heightStatusTimer.restart()  // ← در هر دو حالت تایمر استارت میشه
        }

        function onWeightWritten(success, message) {
            if (success) {
                inputPanel.weightStatusText = appTranslator.tf("status.weightOk", [message])
                inputPanel.weightStatusColor = "green"
                startUpdate.restart()
            } else {
                inputPanel.weightStatusText = appTranslator.tf("status.error", [message])
                inputPanel.weightStatusColor = "red"
                loadingOverlay.hide()
            }
            weightStatusTimer.restart()
        }

        function onBloodPressureWritten(success, message) {
            if (success) {
                inputPanel.bpStatusText = appTranslator.tf("status.bpOk", [message])
                inputPanel.bpStatusColor = "green"
                startUpdate.restart()
            } else {
                inputPanel.bpStatusText = appTranslator.tf("status.error", [message])
                inputPanel.bpStatusColor = "red"
                loadingOverlay.hide()
            }
            bpStatusTimer.restart()
        }

        function onHeartRateWritten(success, message) {
            if (success) {
                inputPanel.heartRateStatusText = appTranslator.tf("status.heartOk", [message])
                inputPanel.heartRateStatusColor = "green"
                startUpdate.restart()
            } else {
                inputPanel.heartRateStatusText = appTranslator.tf("status.error", [message])
                inputPanel.heartRateStatusColor = "red"
                loadingOverlay.hide()
            }
            heartRateStatusTimer.restart()
        }

        function onBloodGlucoseWritten(success, message) {
            if (success) {
                inputPanel.bloodGlucoseStatusText = appTranslator.tf("status.glucoseOk", [message])
                inputPanel.bloodGlucoseStatusColor = "green"
                startUpdate.restart()
            } else {
                inputPanel.bloodGlucoseStatusText = appTranslator.tf("status.error", [message])
                inputPanel.bloodGlucoseStatusColor = "red"
                loadingOverlay.hide()
            }
            bloodGlucoseStatusTimer.restart()
        }

        function onOxygenSaturationWritten(success, message) {
            if (success) {
                inputPanel.oxygenSaturationStatusText = appTranslator.tf("status.spo2Ok", [message])
                inputPanel.oxygenSaturationStatusColor = "green"
                startUpdate.restart()
            } else {
                inputPanel.oxygenSaturationStatusText = appTranslator.tf("status.error", [message])
                inputPanel.oxygenSaturationStatusColor = "red"
                loadingOverlay.hide()
            }
            oxygenSaturationTimer.restart()
        }

        function onMenstruationFlowWritten(success, message) {
            if (success) {
                inputPanel.menstruationStatusText  = appTranslator.tf("status.ok", [message])
                inputPanel.menstruationStatusColor = "#2E7D32"
                inputPanel.periodActive = true   // دوره شروع شد
                startUpdate.restart()
            } else {
                inputPanel.menstruationStatusText  = appTranslator.tf("status.error", [message])
                inputPanel.menstruationStatusColor = "red"
            }
            menstruationStatusTimer.restart()
        }

        function onMenstruationPeriodWritten(success, message) {
            if (success) {
                inputPanel.periodEndStatusText  = appTranslator.tf("status.ok", [message])
                inputPanel.periodEndStatusColor = "#2E7D32"
                inputPanel.periodActive = false  // دوره تموم شد
                startUpdate.restart()
            } else {
                inputPanel.periodEndStatusText  = appTranslator.tf("status.error", [message])
                inputPanel.periodEndStatusColor = "red"
            }
            periodEndStatusTimer.restart()
        }

        function onPeriodStateChanged(state) {
            inputPanel.periodActive = state
        }

        function onMenstruationDataRead(jsonData) {
            console.log("[MAIN] menstruationDataRead raw:", jsonData.substring(0, 200))

            var root
            try {
                root = JSON.parse(jsonData)
            } catch(e) {
                console.warn("[MAIN] JSON parse error:", e)
                return
            }

            var periods = root.periods || []
            var flows   = root.flows   || []

            console.log("[MAIN] periods:", periods.length, "| flows:", flows.length)

            if (periods.length === 0) {
                console.log("[MAIN] No menstruation data")
                chartView.menstruationPeriods = []
                return
            }

            var result = []
            for (var i = 0; i < periods.length; i++) {
                var p = periods[i]

                // ✅ مستقیم عدد - نه Date، نه String
                var startMs = p.startMs
                var endMs   = p.endMs

                if (isNaN(startMs) || isNaN(endMs)) {
                    console.warn("[MAIN] ❌ NaN ms at period", i)
                    continue
                }

                console.log("[MAIN] period[" + i + "]:",
                            new Date(startMs).toISOString(),
                            "→", new Date(endMs).toISOString())

                // ── flows مرتبط با این دوره ───────────────────────────
                var segFlows = []
                for (var j = 0; j < flows.length; j++) {
                    var f = flows[j]
                    if (f.timeMs >= startMs && f.timeMs <= endMs) {
                        segFlows.push({ time: f.timeMs, level: f.level })
                    }
                }

                console.log("[MAIN] period[" + i + "] flows:", segFlows.length)

                result.push({ start: startMs, end: endMs, flows: segFlows })
            }

            console.log("[MAIN] ✅ menstruationPeriods:", result.length)
            chartView.menstruationPeriods = result
        }

        function onNewDataRead(hList, wList, bpSystolicList, bpDiastolicList, heartRateList, bloodGlucoseList, oxygenSaturationList) {
            chartView.heightSeries.clear()
            chartView.weightSeries.clear()
            chartView.bpSystolicSeries.clear()
            chartView.bpDiastolicSeries.clear()
            chartView.heartRateSeries.clear()
            chartView.bloodGlucoseSeries.clear()
            chartView.oxygenSaturationSeries.clear()

            let minTime = Number.MAX_VALUE

            if (hList.length > 0) {
                let minH = 140, maxH = 200
                minH = (hList[0].y * 100) - 10
                maxH = (hList[0].y * 100) + 10
                if(hList[0].x < minTime) minTime = hList[0].x
                // پردازش داده‌های قد
                for (let i = 0; i < hList.length; i++) {
                    let hi = hList[i].y * 100
                    chartView.heightSeries.append(hList[i].x, hi)
                    if (hi < minH) minH = hi - 10
                    if (hi > maxH) maxH = hi + 10
                }

                chartView.heightAxis.min = minH
                chartView.heightAxis.max = maxH
            }

            if (wList.length > 0) {
                let minW = 50, maxW = 120
                minW = wList[0].y - 1
                maxW = wList[0].y + 1
                if(wList[0].x < minTime) minTime = wList[0].x
                // پردازش داده‌های وزن
                for (let i = 0; i < wList.length; i++) {
                    let wi = wList[i].y
                    chartView.weightSeries.append(wList[i].x, wi)
                    if (wi < minW) minW = wi - 1
                    if (wi > maxW) maxW = wi + 1
                }

                chartView.weightAxis.min = minW
                chartView.weightAxis.max = maxW
            }

            if (bpDiastolicList.length > 0) {
                let minBP = 60, maxBP = 140
                minBP = bpDiastolicList[0].y - 1
                maxBP = bpSystolicList[0].y + 1
                if(bpSystolicList[0].x < minTime) minTime = bpSystolicList[0].x
                // پردازش داده‌های فشار خون
                for (let i = 0; i < bpSystolicList.length; i++) {
                    chartView.bpSystolicSeries.append(bpSystolicList[i].x, bpSystolicList[i].y)
                    chartView.bpDiastolicSeries.append(bpDiastolicList[i].x, bpDiastolicList[i].y)

                    if (bpSystolicList[i].y < minBP) minBP = bpSystolicList[i].y
                    if (bpSystolicList[i].y > maxBP) maxBP = bpSystolicList[i].y
                    if (bpDiastolicList[i].y < minBP) minBP = bpDiastolicList[i].y
                    if (bpDiastolicList[i].y > maxBP) maxBP = bpDiastolicList[i].y
                }

                let bpMargin = (maxBP - minBP) * 0.1
                chartView.bpAxis.min = minBP - bpMargin
                chartView.bpAxis.max = maxBP + bpMargin
            }

            if (heartRateList.length > 0) {
                let minHR = 50, maxHR = 120
                minHR = heartRateList[0].y - 1
                maxHR = heartRateList[0].y + 1
                if(heartRateList[0].x < minTime) minTime = heartRateList[0].x
                // === پردازش ضربان قلب ===
                console.log("heartRateList siz : " + heartRateList.length)
                for (let i = 0; i < heartRateList.length; i++) {
                    let hr = heartRateList[i].y
                    chartView.heartRateSeries.append(heartRateList[i].x, hr)
                    if (hr < minHR) minHR = hr - 1
                    if (hr > maxHR) maxHR = hr + 1
                }

                chartView.hrAxis.min = minHR
                chartView.hrAxis.max = maxHR
            }

            if (bloodGlucoseList.length > 0) {
                let minBG = 70, maxBG = 200
                minBG = bloodGlucoseList[0].y - 1
                maxBG = bloodGlucoseList[0].y + 1
                if(bloodGlucoseList[0].x < minTime) minTime = bloodGlucoseList[0].x
                // === پردازش قند خون ===
                for (let i = 0; i < bloodGlucoseList.length; i++) {
                    let bg = bloodGlucoseList[i].y
                    chartView.bloodGlucoseSeries.append(bloodGlucoseList[i].x, bg)
                    if (bg < minBG) minBG = bg - 2
                    if (bg > maxBG) maxBG = bg + 2
                }

                chartView.bgAxis.min = minBG
                chartView.bgAxis.max = maxBG
            }

            if (oxygenSaturationList.length > 0) {
                let minSpo2 = 85, maxSpo2 = 100
                minSpo2 = oxygenSaturationList[0].y - 1
                maxSpo2 = oxygenSaturationList[0].y + 1
                if(maxSpo2 > 100) maxSpo2 = 100
                if(oxygenSaturationList[0].x < minTime) minTime = oxygenSaturationList[0].x
                // پردازش داده‌های SPO2
                for (let i = 0; i < oxygenSaturationList.length; i++) {
                    let Spoi = oxygenSaturationList[i].y
                    chartView.oxygenSaturationSeries.append(oxygenSaturationList[i].x, Spoi)
                    if (Spoi < minSpo2) minSpo2 = Spoi - 1
                    if (Spoi > maxSpo2) maxSpo2 = Spoi + 1
                }

                chartView.spo2Axis.min = minSpo2
                chartView.spo2Axis.max = maxSpo2
            }

            // تنظیم محدوده محورهای زمان
            chartView.xAxis.min = new Date(minTime)
            chartView.xAxis.max = new Date(Date.now())


            loadingOverlay.hide()
        }
    }
}
