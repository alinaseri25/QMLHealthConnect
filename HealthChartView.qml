import QtQuick
import QtCharts

Item {
    id: root

    // ── Properties قابل تنظیم از بیرون ──
    property var themeManager
    property var translator

    property alias heightSeries:            chartView.heightSeries
    property alias weightSeries:            chartView.weightSeries
    property alias bpSystolicSeries:        chartView.bpSystolicSeries
    property alias bpDiastolicSeries:       chartView.bpDiastolicSeries
    property alias heartRateSeries:         chartView.heartRateSeries
    property alias bloodGlucoseSeries:      chartView.bloodGlucoseSeries
    property alias oxygenSaturationSeries:  chartView.oxygenSaturationSeries

    property alias xAxis:       chartView.xAxis
    property alias heightAxis:  chartView.heightAxis
    property alias weightAxis:  chartView.weightAxis
    property alias bpAxis:      chartView.bpAxis
    property alias hrAxis:      chartView.hrAxis
    property alias bgAxis:      chartView.bgAxis
    property alias spo2Axis:    chartView.spo2Axis

    property alias plotArea: chartView.plotArea

    property alias heightAxisVisible:           chartView.heightAxisVisible
    property alias weightAxisVisible:           chartView.weightAxisVisible
    property alias bpAxisVisible:               chartView.bpAxisVisible
    property alias heartRateAxisVisible:        chartView.heartRateAxisVisible
    property alias bloodGlucoseAxisVisible:     chartView.bloodGlucoseAxisVisible
    property alias oxygenSaturationAxisVisible: chartView.oxygenSaturationAxisVisible

    property var menstruationPeriods: []

    function findClosestPoint(targetX) { return chartView.findClosestPoint(targetX) }
    function clearAll()                { chartView.clearAll() }

    // ── ChartView اصلی ──
    ChartView {
        id: chartView
        anchors.fill: parent

        property var themeManager: root.themeManager

        property alias heightSeries:            spLine1
        property alias weightSeries:            spLine2
        property alias bpSystolicSeries:        spLine3
        property alias bpDiastolicSeries:       spLine4
        property alias heartRateSeries:         spLine5
        property alias bloodGlucoseSeries:      spLine6
        property alias oxygenSaturationSeries:  spLine7

        property alias xAxis:      axisX
        property alias heightAxis: axisY1
        property alias weightAxis: axisY2
        property alias bpAxis:     axisY3
        property alias hrAxis:     axisY5
        property alias bgAxis:     axisY6
        property alias spo2Axis:   axisY7

        property bool heightAxisVisible:           false
        property bool weightAxisVisible:           false
        property bool bpAxisVisible:               false
        property bool heartRateAxisVisible:        false
        property bool bloodGlucoseAxisVisible:     false
        property bool oxygenSaturationAxisVisible: false

        property bool tooltipEnabled: true

        antialiasing: true
        animationOptions: ChartView.NoAnimation
        legend.alignment: Qt.AlignTop
        legend.visible: false

        backgroundColor: themeManager.cardColor
        titleColor: themeManager.primaryTextColor
        legend.color: themeManager.primaryTextColor
        legend.labelColor: themeManager.primaryTextColor

        Behavior on backgroundColor { ColorAnimation { duration: 300 } }

        // ===== محورها =====

        DateTimeAxis {
            id: axisX
            format: "yyyy/MM/dd hh:mm:ss"
            tickCount: 6
            min: new Date(Date.now())
            max: new Date(Date.now() + 10000)

            color: themeManager.axisColor
            labelsColor: themeManager.axisLabelColor
            gridLineColor: themeManager.gridColor

            labelsAngle: -45
            labelsFont.pixelSize: 8
            labelsFont.family: "Vazir"
            labelsFont.weight: Font.Normal
            labelsFont.italic: false

            Behavior on color { ColorAnimation { duration: 300 } }
            Behavior on labelsColor { ColorAnimation { duration: 300 } }
            Behavior on gridLineColor { ColorAnimation { duration: 300 } }
        }

        ValueAxis {
            id: axisY1
            min: 150
            max: 200
            tickCount: 5
            labelFormat: "%.1f"
            titleText: root.translator ? root.translator.t("chart.axes.height") : "Height (cm)"
            visible: chartView.heightAxisVisible

            color: themeManager.chartHeightColor
            labelsColor: themeManager.chartHeightColor
            titleBrush: themeManager.chartHeightColor
            gridLineColor: themeManager.gridColor

            Behavior on color { ColorAnimation { duration: 300 } }
            Behavior on labelsColor { ColorAnimation { duration: 300 } }
            Behavior on gridLineColor { ColorAnimation { duration: 300 } }
        }

        ValueAxis {
            id: axisY2
            min: 40
            max: 50
            tickCount: 5
            labelFormat: "%.1f"
            titleText: root.translator ? root.translator.t("chart.axes.weight") : "Weight (kg)"
            visible: chartView.weightAxisVisible

            color: themeManager.chartWeightColor
            labelsColor: themeManager.chartWeightColor
            titleBrush: themeManager.chartWeightColor
            gridLineColor: themeManager.gridColor

            Behavior on color { ColorAnimation { duration: 300 } }
            Behavior on labelsColor { ColorAnimation { duration: 300 } }
            Behavior on gridLineColor { ColorAnimation { duration: 300 } }
        }

        ValueAxis {
            id: axisY3
            min: 60
            max: 200
            tickCount: 8
            labelFormat: "%.0f"
            titleText: root.translator ? root.translator.t("chart.axes.bp") : "Blood Pressure (mmHg)"
            visible: chartView.bpAxisVisible

            color: themeManager.chartBPSystolicColor
            labelsColor: themeManager.chartBPSystolicColor
            titleBrush: themeManager.chartBPSystolicColor
            gridLineColor: themeManager.gridColor

            Behavior on color { ColorAnimation { duration: 300 } }
            Behavior on labelsColor { ColorAnimation { duration: 300 } }
            Behavior on gridLineColor { ColorAnimation { duration: 300 } }
        }

        ValueAxis {
            id: axisY5
            min: 100
            max: 40
            tickCount: 5
            labelFormat: "%.0f"
            titleText: root.translator ? root.translator.t("chart.axes.heartRate") : "Heart Rate (bpm)"
            visible: chartView.heartRateAxisVisible

            color: themeManager.chartHeartRateColor
            labelsColor: themeManager.chartHeartRateColor
            titleBrush: themeManager.chartHeartRateColor
            gridLineColor: themeManager.gridColor

            Behavior on color { ColorAnimation { duration: 300 } }
            Behavior on labelsColor { ColorAnimation { duration: 300 } }
            Behavior on gridLineColor { ColorAnimation { duration: 300 } }
        }

        ValueAxis {
            id: axisY6
            min: 100
            max: 40
            tickCount: 5
            labelFormat: "%.1f"
            titleText: root.translator ? root.translator.t("chart.axes.bloodGlucose") : "Blood Glucose (mg/dL)"
            visible: chartView.bloodGlucoseAxisVisible

            color: themeManager.chartBloodGlucoseColor
            labelsColor: themeManager.chartBloodGlucoseColor
            titleBrush: themeManager.chartBloodGlucoseColor
            gridLineColor: themeManager.gridColor

            Behavior on color { ColorAnimation { duration: 300 } }
            Behavior on labelsColor { ColorAnimation { duration: 300 } }
            Behavior on gridLineColor { ColorAnimation { duration: 300 } }
        }

        ValueAxis {
            id: axisY7
            min: 85.0
            max: 100.0
            tickCount: 4
            labelFormat: "%.1f"
            titleText: root.translator ? root.translator.t("chart.axes.oxygenSaturation") : "Oxygen Saturation (%)"
            visible: chartView.oxygenSaturationAxisVisible

            color: themeManager.chartOxygenSaturationColor
            labelsColor: themeManager.chartOxygenSaturationColor
            titleBrush: themeManager.chartOxygenSaturationColor
            gridLineColor: themeManager.gridColor

            Behavior on color { ColorAnimation { duration: 300 } }
            Behavior on labelsColor { ColorAnimation { duration: 300 } }
            Behavior on gridLineColor { ColorAnimation { duration: 300 } }
        }

        // ===== سری‌های داده =====

        LineSeries {
            id: spLine1
            name: root.translator ? root.translator.t("chart.series.height") : "Height"
            useOpenGL: true
            axisX: axisX
            axisY: axisY1
            color: themeManager.chartHeightColor
            width: 2
            pointsVisible: true
            Behavior on color { ColorAnimation { duration: 300 } }
        }

        LineSeries {
            id: spLine2
            name: root.translator ? root.translator.t("chart.series.weight") : "Weight"
            useOpenGL: true
            axisX: axisX
            axisY: axisY2
            color: themeManager.chartWeightColor
            width: 2
            pointsVisible: true
            Behavior on color { ColorAnimation { duration: 300 } }
        }

        LineSeries {
            id: spLine3
            name: root.translator ? root.translator.t("chart.series.bpSystolic") : "Systolic"
            useOpenGL: true
            width: 2
            axisX: axisX
            axisY: axisY3
            color: themeManager.chartBPSystolicColor
            pointsVisible: true
            Behavior on color { ColorAnimation { duration: 300 } }
        }

        LineSeries {
            id: spLine4
            name: root.translator ? root.translator.t("chart.series.bpDiastolic") : "Diastolic"
            useOpenGL: true
            width: 2
            axisX: axisX
            axisY: axisY3
            color: themeManager.chartBPDiastolicColor
            pointsVisible: true
            Behavior on color { ColorAnimation { duration: 300 } }
        }

        LineSeries {
            id: spLine5
            name: root.translator ? root.translator.t("chart.series.heartRate") : "Heart Rate"
            useOpenGL: true
            axisX: axisX
            axisY: axisY5
            color: themeManager.chartHeartRateColor
            width: 2
            pointsVisible: true
            Behavior on color { ColorAnimation { duration: 300 } }
        }

        LineSeries {
            id: spLine6
            name: root.translator ? root.translator.t("chart.series.bloodGlucose") : "Blood Glucose"
            useOpenGL: true
            axisX: axisX
            axisY: axisY6
            color: themeManager.chartBloodGlucoseColor
            width: 2
            pointsVisible: true
            Behavior on color { ColorAnimation { duration: 300 } }
        }

        LineSeries {
            id: spLine7
            name: root.translator ? root.translator.t("chart.series.oxygenSaturation") : "Oxygen Saturation"
            useOpenGL: true
            axisX: axisX
            axisY: axisY7
            color: themeManager.chartOxygenSaturationColor
            width: 2
            pointsVisible: true
            Behavior on color { ColorAnimation { duration: 300 } }
        }

        // ===== 🔥 تابع اصلی: پیدا کردن نزدیک‌ترین نقطه =====
        function findClosestPoint(targetX) {
            var result = {
                found: false,
                x: 0,
                value: 0,
                seriesName: "",
                unit: ""
            }

            var minDistance = Number.MAX_VALUE
            var threshold = (axisX.max.getTime() - axisX.min.getTime()) * 0.05

            var seriesList = [
                { series: spLine1, unit: root.translator ? root.translator.t("chart.units.height") : "cm", name: root.translator ? root.translator.t("chart.series.height") : "Height" },
                { series: spLine2, unit: "kg",    name: root.translator ? root.translator.t("chart.series.weight") : "Weight" },
                { series: spLine3, unit: "mmHg",  name: root.translator ? root.translator.t("chart.series.bpSystolic") : "Systolic" },
                { series: spLine4, unit: "mmHg",  name: root.translator ? root.translator.t("chart.series.bpDiastolic") : "Diastolic" },
                { series: spLine5, unit: "bpm",   name: root.translator ? root.translator.t("chart.series.heartRate") : "Heart Rate" },
                { series: spLine6, unit: "mg/dL", name: root.translator ? root.translator.t("chart.series.bloodGlucose") : "Blood Glucose" },
                { series: spLine7, unit: "%",     name: root.translator ? root.translator.t("chart.series.oxygenSaturation") : "Oxygen Saturation" }
            ]

            for (var i = 0; i < seriesList.length; i++) {
                var s = seriesList[i].series
                for (var j = 0; j < s.count; j++) {
                    var pt = s.at(j)
                    var dist = Math.abs(pt.x - targetX)
                    if (dist < minDistance && dist < threshold) {
                        minDistance = dist
                        result.found      = true
                        result.x          = pt.x
                        result.value      = pt.y
                        result.seriesName = seriesList[i].name
                        result.unit       = seriesList[i].unit
                    }
                }
            }
            return result
        }

        function clearAll() {
            spLine1.clear()
            spLine2.clear()
            spLine3.clear()
            spLine4.clear()
            spLine5.clear()
            spLine6.clear()
            spLine7.clear()
        }

    } // end ChartView

    // ── PeriodTimebar روی plotArea ──
    PeriodTimebar {
        id: periodTimebar
        x:      chartView.plotArea.x
        y:      chartView.plotArea.y + chartView.plotArea.height - 14
        width:  chartView.plotArea.width
        height: 14
        z:      2

        xAxis:      chartView.xAxis
        periodData: root.menstruationPeriods

        // ── DEBUG border ──
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.color: "red"
            border.width: 1
            z: 99
        }
    }

    // Component.onCompleted: {
    //     var now = new Date().getTime()
    //     var day = 24 * 60 * 60 * 1000

    //     // ── تنظیم xAxis قبل از تزریق mock data ──
    //     // اطمینان از اینکه xAxis بازه معتبر دارد
    //     if (chartView.xAxis) {
    //         chartView.xAxis.min = new Date(now - 7 * day)
    //         chartView.xAxis.max = new Date(now)
    //         console.log("[HCV] xAxis forced:",
    //                     chartView.xAxis.min.toISOString(),
    //                     "→", chartView.xAxis.max.toISOString())
    //     }

    //     var mockData = [
    //         {
    //             start: now - 4 * day,
    //             end:   now - 1 * day,
    //             flows: [
    //                 { time: now - 4 * day,       level: 1 },
    //                 { time: now - 3 * day,       level: 2 },
    //                 { time: now - 2 * day,       level: 3 },
    //                 { time: now - 1.5 * day,     level: 2 }
    //             ]
    //         }
    //     ]

    //     console.log("=== Mock periodData injected ===")
    //     console.log("start:", new Date(mockData[0].start).toISOString())
    //     console.log("end:",   new Date(mockData[0].end).toISOString())
    //     console.log("xAxis.min:", chartView.xAxis ? chartView.xAxis.min : "NULL")
    //     console.log("xAxis.max:", chartView.xAxis ? chartView.xAxis.max : "NULL")

    //     menstruationPeriods = mockData

    //     // ── Force repaint پس از تزریق ──
    //     Qt.callLater(function() {
    //         periodTimebar.requestPaint()
    //         console.log("[HCV] forced repaint after mock inject")
    //     })
    // }

} // end Item
