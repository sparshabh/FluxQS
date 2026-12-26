import QtQuick
import Quickshell
import qs.Components
import qs.Modules.Desktop

Item {
    id: root
    implicitWidth: 316
    implicitHeight: cardColumn.implicitHeight + 36
    width: implicitWidth
    height: implicitHeight

    // "AD" = Gregorian, "BS" = Bikram Sambat
    property string calendarSystem: "BS"
    property date displayDate: new Date()
    property string selectedHolidayLabel: ""
    readonly property date today: new Date()

    readonly property var adMonths: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]
    readonly property var bsMonths: [
        "Baisakh", "Jestha", "Ashadh", "Shrawan", "Bhadra", "Ashwin",
        "Kartik", "Mangsir", "Poush", "Magh", "Falgun", "Chaitra"
    ]
    readonly property var bsMonthsNp: [
        "बैशाख", "जेठ", "असार", "श्रावण", "भदौ", "आश्विन",
        "कार्तिक", "मंसिर", "पौष", "माघ", "फाल्गुन", "चैत्र"
    ]
    readonly property var dayHeaders: ["S", "M", "T", "W", "T", "F", "S"]
    readonly property var dayHeadersNp: ["आ", "सो", "मं", "बु", "बि", "शु", "श"]

    // Month lengths for BS years 2082-2084
    readonly property var bsMonthLengths: ({
        2082: [31, 31, 32, 32, 31, 30, 30, 29, 30, 29, 30, 30],
        2083: [31, 32, 31, 32, 31, 30, 30, 30, 29, 30, 29, 31],
        2084: [31, 31, 32, 31, 31, 31, 30, 29, 30, 29, 30, 30]
    })

    // Keyed by "BS-YYYY-M-D" (1-indexed M and D)
    readonly property var bsHolidays: ({
        "2083-1-1": "Nepali New Year",
        "2083-1-18": "Buddha Jayanti / Labour Day",
        "2083-2-15": "Republic Day",
        "2083-5-12": "Raksha Bandhan",
        "2083-5-19": "Krishna Janmashtami",
        "2083-5-29": "Haritalika Teej",
        "2083-6-3": "Constitution Day",
        "2083-6-25": "Ghatasthapana",
        "2083-7-4": "Vijaya Dashami",
        "2083-7-25": "Bhai Tika",
        "2083-7-29": "Chhath Parva",
        "2083-9-9": "Udhauli Parva / Yomari Punhi",
        "2083-9-10": "Christmas Day",
        "2083-9-15": "Tamu Lhosar",
        "2083-9-27": "Prithvi Jayanti",
        "2083-10-1": "Maghi / Maghe Sankranti",
        "2083-10-16": "Martyrs' Day",
        "2083-10-24": "Sonam Lhosar",
        "2083-11-7": "Democracy Day",
        "2083-11-22": "Maha Shivaratri",
        "2083-11-25": "Gyalpo Lhosar",
        "2083-12-7": "Fagu Purnima (Hills)",
        "2083-12-8": "Fagu Purnima (Terai)"
    })

    // Keyed by "AD-M-D" (1-indexed M and D)
    readonly property var adHolidays: ({
        "1-1": "New Year's Day",
        "5-1": "International Labour Day",
        "12-25": "Christmas Day"
    })

    readonly property string activeFontFamily: {
        if (root.calendarSystem === "BS") {
            return "Noto Sans Devanagari, Mukta, " + Variables.fontFamily
        }
        return Variables.fontFamily
    }

    function colorOr(primaryColor, fallbackColor) {
        return primaryColor !== undefined ? primaryColor : fallbackColor
    }

    function toNepaliDigits(val) {
        const map = ["०", "१", "२", "३", "४", "५", "६", "७", "८", "९"]
        return String(val).replace(/[0-9]/g, ch => map[Number(ch)])
    }

    function dayDiffUtc(a, b) {
        const ua = Date.UTC(a.getFullYear(), a.getMonth(), a.getDate())
        const ub = Date.UTC(b.getFullYear(), b.getMonth(), b.getDate())
        return Math.round((ua - ub) / 86400000)
    }

    // Anchor: 2026-12-24 (Gregorian) == 2083-09-09 (9 Poush 2083 BS)
    function adToBs(d) {
        const anchorAd = new Date(2026, 11, 24)
        let diff = dayDiffUtc(d, anchorAd)
        let year = 2083
        let month = 8
        let day = 9

        function lengthsFor(y) {
            return bsMonthLengths[y] || [30, 31, 31, 32, 31, 30, 30, 30, 29, 30, 29, 30]
        }

        while (diff > 0) {
            const lens = lengthsFor(year)
            const remInMonth = lens[month] - day
            if (diff <= remInMonth) {
                day += diff
                diff = 0
            } else {
                diff -= (remInMonth + 1)
                day = 1
                month += 1
                if (month >= 12) { month = 0; year += 1 }
            }
        }

        while (diff < 0) {
            const step = Math.min(-diff, day - 1)
            if (step > 0) {
                day -= step
                diff += step
            } else {
                month -= 1
                if (month < 0) { month = 11; year -= 1 }
                day = lengthsFor(year)[month]
                diff += 1
            }
        }

        return { year: year, month: month, day: day }
    }

    function bsToAd(bsYear, bsMonth, bsDay) {
        const anchorAd = new Date(2026, 11, 24)
        let delta = 0

        function lengthsFor(y) {
            return bsMonthLengths[y] || [30, 31, 31, 32, 31, 30, 30, 30, 29, 30, 29, 30]
        }

        if (bsYear > 2083 || (bsYear === 2083 && (bsMonth > 8 || (bsMonth === 8 && bsDay >= 9)))) {
            let y = 2083, m = 8, d = 9
            while (y < bsYear || m < bsMonth || d < bsDay) {
                const lens = lengthsFor(y)
                if (y === bsYear && m === bsMonth) {
                    delta += (bsDay - d)
                    break
                }
                delta += (lens[m] - d + 1)
                d = 1
                m += 1
                if (m >= 12) { m = 0; y += 1 }
            }
        } else {
            let y = 2083, m = 8, d = 9
            while (y > bsYear || m > bsMonth || d > bsDay) {
                if (y === bsYear && m === bsMonth) {
                    delta -= (d - bsDay)
                    break
                }
                delta -= d
                m -= 1
                if (m < 0) { m = 11; y -= 1 }
                d = lengthsFor(y)[m]
            }
        }

        return new Date(anchorAd.getFullYear(), anchorAd.getMonth(), anchorAd.getDate() + delta)
    }

    function shiftMonth(delta) {
        root.selectedHolidayLabel = ""
        if (root.calendarSystem === "BS") {
            const cur = adToBs(root.displayDate)
            let m = cur.month + delta
            let y = cur.year
            while (m < 0) { m += 12; y -= 1 }
            while (m >= 12) { m -= 12; y += 1 }
            const lens = bsMonthLengths[y] || [30, 31, 31, 32, 31, 30, 30, 30, 29, 30, 29, 30]
            root.displayDate = bsToAd(y, m, Math.min(cur.day, lens[m]))
        } else {
            root.displayDate = new Date(root.displayDate.getFullYear(), root.displayDate.getMonth() + delta, 1)
        }
    }

    function holidayNameFor(system, year, month1, day) {
        if (system === "BS") {
            return bsHolidays["BS-" + year + "-" + month1 + "-" + day] || ""
        }
        return adHolidays["AD-" + month1 + "-" + day] || ""
    }

    readonly property var headerInfo: {
        if (root.calendarSystem === "BS") {
            const bs = adToBs(root.displayDate)
            return { title: bsMonthsNp[bs.month] + " " + toNepaliDigits(bs.year) }
        }
        return {
            title: adMonths[root.displayDate.getMonth()] + " " + root.displayDate.getFullYear()
        }
    }

    readonly property var calendarCells: {
        const cells = []
        const todayBs = adToBs(root.today)
        let defaultHoliday = ""

        if (root.calendarSystem === "BS") {
            const bs = adToBs(root.displayDate)
            const firstAd = bsToAd(bs.year, bs.month, 1)
            const startDow = firstAd.getDay()
            const lens = bsMonthLengths[bs.year] || [30, 31, 31, 32, 31, 30, 30, 30, 29, 30, 29, 30]
            const daysInMonth = lens[bs.month]

            for (let i = 0; i < startDow; i++) {
                cells.push({ day: "", isToday: false, inMonth: false, isWeekend: false, holiday: "" })
            }
            for (let d = 1; d <= daysInMonth; d++) {
                const dow = (startDow + d - 1) % 7
                const isToday = (bs.year === todayBs.year && bs.month === todayBs.month && d === todayBs.day)
                const hName = holidayNameFor("BS", bs.year, bs.month + 1, d)
                if (isToday && hName) defaultHoliday = hName
                cells.push({
                    day: toNepaliDigits(d),
                    isToday: isToday,
                    inMonth: true,
                    isWeekend: dow === 6,
                    holiday: hName
                })
            }
        } else {
            const y = root.displayDate.getFullYear()
            const m = root.displayDate.getMonth()
            const firstDow = new Date(y, m, 1).getDay()
            const daysInMonth = new Date(y, m + 1, 0).getDate()

            for (let i = 0; i < firstDow; i++) {
                cells.push({ day: "", isToday: false, inMonth: false, isWeekend: false, holiday: "" })
            }
            for (let d = 1; d <= daysInMonth; d++) {
                const dow = (firstDow + d - 1) % 7
                const isToday = (
                    y === root.today.getFullYear() &&
                    m === root.today.getMonth() &&
                    d === root.today.getDate()
                )
                const hName = holidayNameFor("AD", y, m + 1, d)
                if (isToday && hName) defaultHoliday = hName
                cells.push({
                    day: String(d),
                    isToday: isToday,
                    inMonth: true,
                    isWeekend: dow === 6,
                    holiday: hName
                })
            }
        }

        if (!root.selectedHolidayLabel && defaultHoliday) {
            root.selectedHolidayLabel = defaultHoliday
        }
        return cells
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 28
        color: Colors.surface_container_lowest
        clip: true

        Column {
            id: cardColumn
            width: parent.width - 36
            x: 18
            y: 16
            spacing: 6

            // Header: Month Year + BS/AD pill toggle + prev/next
            Row {
                height: 28
                width: parent.width
                spacing: 8

                Text {
                    text: root.headerInfo.title
                    color: Colors.on_surface
                    font.family: root.activeFontFamily
                    font.pixelSize: root.calendarSystem === "BS" ? 20 : 17
                    font.weight: Font.Medium
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    width: Math.max(80, parent.width - togglePill.width - navRow.width - 16)
                }

                Rectangle {
                    id: togglePill
                    height: 24
                    width: bsBtn.width + adBtn.width + 6
                    radius: 12
                    color: "transparent"
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        id: toggleThumb
                        width: 30
                        height: 20
                        radius: 10
                        y: 2
                        x: root.calendarSystem === "AD" ? 35 : 3
                        color: Colors.primary_container

                        Behavior on x {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    Row {
                        id: toggleRow
                        anchors.centerIn: parent
                        spacing: 2

                        Item {
                            id: bsBtn
                            width: 30
                            height: 20

                            Text {
                                anchors.centerIn: parent
                                text: "BS"
                                color: root.calendarSystem === "BS" ? Colors.on_primary_container : Colors.on_surface_variant
                                font.family: Variables.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.DemiBold

                                Behavior on color {
                                    ColorAnimation { duration: 140 }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.selectedHolidayLabel = ""
                                    root.calendarSystem = "BS"
                                }
                            }
                        }

                        Item {
                            id: adBtn
                            width: 30
                            height: 20

                            Text {
                                anchors.centerIn: parent
                                text: "AD"
                                color: root.calendarSystem === "AD" ? Colors.on_primary_container : Colors.on_surface_variant
                                font.family: Variables.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.DemiBold

                                Behavior on color {
                                    ColorAnimation { duration: 140 }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.selectedHolidayLabel = ""
                                    root.calendarSystem = "AD"
                                }
                            }
                        }
                    }
                }

                Row {
                    id: navRow
                    spacing: 4
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        width: 24
                        height: 24
                        radius: 12
                        color: "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "‹"
                            color: Colors.on_surface_variant
                            font.family: Variables.fontFamily
                            font.pixelSize: 16
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.shiftMonth(-1)
                        }
                    }

                    Rectangle {
                        width: 24
                        height: 24
                        radius: 12
                        color: "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "›"
                            color: Colors.on_surface_variant
                            font.family: Variables.fontFamily
                            font.pixelSize: 16
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.shiftMonth(1)
                        }
                    }
                }
            }

            // Weekday headers
            Row {
                id: weekdayRow
                width: parent.width
                height: 20

                Repeater {
                    model: root.calendarSystem === "BS" ? root.dayHeadersNp : root.dayHeaders
                    Item {
                        width: weekdayRow.width / 7
                        height: weekdayRow.height

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            color: index === 6
                                ? root.colorOr(Colors.error, Colors.on_surface_variant)
                                : Colors.on_surface_variant
                            font.family: root.activeFontFamily
                            font.pixelSize: root.calendarSystem === "BS" ? 14 : 12
                            font.weight: Font.Medium
                        }
                    }
                }
            }

            // Days grid (square cells)
            Grid {
                id: daysGrid
                width: parent.width
                columns: 7
                spacing: 3

                Repeater {
                    model: root.calendarCells
                    Item {
                        width: (daysGrid.width - 18) / 7
                        height: width

                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            visible: modelData.inMonth
                            color: modelData.isToday
                                ? Colors.primary
                                : (modelData.holiday !== "" ? root.colorOr(Colors.secondary_container, "transparent") : "transparent")

                            Text {
                                anchors.centerIn: parent
                                text: modelData.day
                                color: modelData.isToday
                                    ? root.colorOr(Colors.on_primary, Colors.surface_container_lowest)
                                    : (modelData.isWeekend
                                        ? root.colorOr(Colors.error, Colors.on_surface)
                                        : (modelData.holiday !== ""
                                            ? root.colorOr(Colors.on_secondary_container, Colors.primary)
                                            : Colors.on_surface))
                                font.family: root.activeFontFamily
                                font.pixelSize: root.calendarSystem === "BS" ? 15 : 12
                                font.weight: (modelData.isToday || modelData.holiday !== "") ? Font.DemiBold : Font.Normal
                            }
                        }

                        // Holiday indicator dot
                        Rectangle {
                            width: 4
                            height: 4
                            radius: 2
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 3
                            visible: modelData.inMonth && modelData.holiday !== "" && !modelData.isToday
                            color: Colors.primary
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: modelData.inMonth && modelData.holiday !== ""
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectedHolidayLabel = modelData.holiday
                        }
                    }
                }
            }

            // Holiday caption footer (only takes height when non-empty)
            Text {
                width: parent.width
                height: text !== "" ? 16 : 0
                text: root.selectedHolidayLabel
                visible: text !== ""
                color: Colors.on_surface_variant
                font.family: Variables.fontFamily
                font.pixelSize: 11
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
        }
    }
}
