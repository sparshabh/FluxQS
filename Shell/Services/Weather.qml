pragma Singleton

import QtQuick
import Quickshell

import qs.Settings.User as UserSettings
import qs.Components

Singleton {
    id: weather

    property bool loading: false
    property bool loaded: false
    property string error: ""
    property string condition: "Clear"
    property string iconCode: "clear"
    property string weatherIcon: "cloud"
    property color weatherColor: Colors.text
    property real temperature: 0.0
    property real feelsLike: 0.0
    property int humidity: 0
    property bool isDay: true
    property int currentOwmId: 800
    property string lastOwmIcon: ""
    property int sunrise: 0
    property int sunset: 0
    property string unit: UserSettings.Weather.units
    property var hourly: []
    property var daily: []

    function _computeIsDay(owmIcon) {
        if (sunrise > 0 && sunset > 0) {
            const nowSec = Math.floor(Date.now() / 1000)
            return nowSec >= sunrise && nowSec < sunset
        }
        const iconStr = owmIcon || weather.lastOwmIcon || ""
        if (iconStr && String(iconStr).endsWith("n"))
            return false
        if (iconStr && String(iconStr).endsWith("d"))
            return true
        const hr = new Date().getHours()
        return hr >= 6 && hr < 18
    }

    function updateWeatherIcon(owmId, dayFlag) {
        const day = (dayFlag === 1 || dayFlag === true)
        if (!day) {
            weatherIcon = (owmId === 800) ? "clear_night" : "nights_stay"
            weatherColor = Colors.tertiary
            return
        }

        if (owmId === 800) {
            weatherIcon = "sunny"
            weatherColor = Colors.primary
        } else if (owmId === 801 || owmId === 802) {
            weatherIcon = "partly_cloudy_day"
            weatherColor = Colors.primary
        } else if (owmId === 803 || owmId === 804) {
            weatherIcon = "cloud"
            weatherColor = Colors.on_surface_variant
        } else if (owmId >= 700 && owmId < 800) {
            weatherIcon = "foggy"
            weatherColor = Colors.outline
        } else if ((owmId >= 300 && owmId < 400) || (owmId >= 500 && owmId < 600)) {
            weatherIcon = "rainy"
            weatherColor = Colors.secondary
        } else if (owmId >= 600 && owmId < 700) {
            weatherIcon = "weather_snowy"
            weatherColor = Colors.text
        } else if (owmId >= 200 && owmId < 300) {
            weatherIcon = "thunderstorm"
            weatherColor = Colors.primary
        } else {
            weatherIcon = "cloud"
            weatherColor = Colors.text
        }
    }

    function _mapOwmCode(owmId, dayFlag) {
        const day = (dayFlag === 1 || dayFlag === true)
        if (!day) {
            return {
                condition: (owmId === 800) ? "Clear" : "Night",
                icon: (owmId === 800) ? "clear-night" : "night",
                glyph: (owmId === 800) ? "clear_night" : "nights_stay",
                color: Colors.tertiary
            }
        }

        if (owmId === 800) {
            return {
                condition: "Clear",
                icon: "clear",
                glyph: "sunny",
                color: Colors.primary
            }
        }
        if (owmId === 801 || owmId === 802) {
            return {
                condition: "Partly Cloudy",
                icon: "partly-cloudy",
                glyph: "partly_cloudy_day",
                color: Colors.primary
            }
        }
        if (owmId === 803 || owmId === 804) {
            return {
                condition: "Overcast",
                icon: "cloudy",
                glyph: "cloud",
                color: Colors.on_surface_variant
            }
        }
        if (owmId >= 700 && owmId < 800) {
            return {
                condition: "Fog",
                icon: "fog",
                glyph: "foggy",
                color: Colors.outline
            }
        }
        if (owmId >= 300 && owmId < 400) {
            return {
                condition: "Drizzle",
                icon: "rain",
                glyph: "rainy",
                color: Colors.secondary
            }
        }
        if (owmId >= 500 && owmId < 600) {
            return {
                condition: "Rain",
                icon: "rain",
                glyph: "rainy",
                color: Colors.secondary
            }
        }
        if (owmId >= 600 && owmId < 700) {
            return {
                condition: "Snow",
                icon: "snow",
                glyph: "weather_snowy",
                color: Colors.text
            }
        }
        if (owmId >= 200 && owmId < 300) {
            return {
                condition: "Thunderstorm",
                icon: "thunderstorm",
                glyph: "thunderstorm",
                color: Colors.primary
            }
        }
        return {
            condition: "Unknown",
            icon: "cloudy",
            glyph: "cloud",
            color: Colors.text
        }
    }

    function _fetchForecast(apiKey, unitsParam) {
        const forecastUrl = "https://api.openweathermap.org/data/2.5/forecast"
            + "?lat=" + encodeURIComponent(Location.latitude)
            + "&lon=" + encodeURIComponent(Location.longitude)
            + "&units=" + unitsParam
            + "&appid=" + encodeURIComponent(apiKey)

        const xhr = new XMLHttpRequest()
        xhr.open("GET", forecastUrl)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) return

            try {
                const data = JSON.parse(xhr.responseText)
                if (!data.list) return

                const hList = []
                const dayBuckets = {}
                const maxSlots = Math.max(1, Math.ceil(UserSettings.Weather.hourlyHours / 3))

                for (let i = 0; i < data.list.length; i++) {
                    const item = data.list[i]
                    const w = (item.weather && item.weather.length > 0) ? item.weather[0] : null
                    const owmId = w ? Number(w.id) : 801
                    const slotIsDay = !(w && w.icon && String(w.icon).endsWith("n"))
                    const mapped = _mapOwmCode(owmId, slotIsDay)

                    if (i < maxSlots) {
                        hList.push({
                            time: item.dt_txt || "",
                            temperature: Number(item.main && item.main.temp) || 0.0,
                            condition: (w && w.main) ? w.main : mapped.condition,
                            iconCode: mapped.icon,
                            weatherIcon: mapped.glyph,
                            weatherColor: mapped.color
                        })
                    }

                    const dateKey = item.dt_txt ? String(item.dt_txt).slice(0, 10) : ""
                    if (dateKey) {
                        const tMin = Number(item.main && item.main.temp_min)
                        const tMax = Number(item.main && item.main.temp_max)
                        if (!dayBuckets[dateKey]) {
                            dayBuckets[dateKey] = {
                                date: dateKey,
                                tempMin: tMin,
                                tempMax: tMax,
                                condition: (w && w.main) ? w.main : mapped.condition,
                                iconCode: mapped.icon,
                                weatherIcon: mapped.glyph,
                                weatherColor: mapped.color
                            }
                        } else {
                            if (!isNaN(tMin)) dayBuckets[dateKey].tempMin = Math.min(dayBuckets[dateKey].tempMin, tMin)
                            if (!isNaN(tMax)) dayBuckets[dateKey].tempMax = Math.max(dayBuckets[dateKey].tempMax, tMax)
                            if (slotIsDay) {
                                dayBuckets[dateKey].condition = (w && w.main) ? w.main : mapped.condition
                                dayBuckets[dateKey].iconCode = mapped.icon
                                dayBuckets[dateKey].weatherIcon = mapped.glyph
                                dayBuckets[dateKey].weatherColor = mapped.color
                            }
                        }
                    }
                }

                hourly = hList
                const dates = Object.keys(dayBuckets).sort().slice(0, UserSettings.Weather.forecastDays)
                daily = dates.map(d => dayBuckets[d])
            } catch (e) {
            }
        }
        xhr.send()
    }

    function refresh() {
        if (!Location.ready) {
            loading = false
            return
        }
        const apiKey = (UserSettings.Weather.apiKey || "").trim()
        if (!apiKey || apiKey === "YOUR_OPENWEATHER_API_KEY") {
            loading = false
            error = "Missing OpenWeather API key"
            return
        }
        if (loading) return

        loading = true
        error = ""

        const unitsParam = (unit === "imperial") ? "imperial" : "metric"
        const url = "https://api.openweathermap.org/data/2.5/weather"
            + "?lat=" + encodeURIComponent(Location.latitude)
            + "&lon=" + encodeURIComponent(Location.longitude)
            + "&units=" + unitsParam
            + "&appid=" + encodeURIComponent(apiKey)

        const xhr = new XMLHttpRequest()
        xhr.open("GET", url)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            loading = false

            if (xhr.status !== 200) {
                error = "OpenWeather request failed (HTTP " + xhr.status + ")"
                return
            }

            try {
                const data = JSON.parse(xhr.responseText)
                loaded = true
                if (data.sys) {
                    sunrise = Number(data.sys.sunrise) || 0
                    sunset = Number(data.sys.sunset) || 0
                }
                if (data.main) {
                    temperature = Number(data.main.temp) || 0.0
                    feelsLike = Number(data.main.feels_like) || 0.0
                    humidity = Math.round(Number(data.main.humidity) || 0)
                }
                if (data.weather && data.weather.length > 0) {
                    const w = data.weather[0]
                    currentOwmId = Number(w.id) || 801
                    lastOwmIcon = w.icon ? String(w.icon) : ""
                    isDay = _computeIsDay(lastOwmIcon)
                    const mapped = _mapOwmCode(currentOwmId, isDay)
                    updateWeatherIcon(currentOwmId, isDay)
                    condition = w.main || mapped.condition
                    iconCode = mapped.icon
                }
                weather._fetchForecast(apiKey, unitsParam)
            } catch (e) {
                error = "Failed to parse OpenWeather response"
            }
        }
        xhr.send()
    }

    // Re-evaluates sunrise/sunset every minute so day/night icons flip immediately at dusk/dawn.
    Timer {
        interval: 60000
        running: weather.loaded
        repeat: true
        onTriggered: {
            const nextIsDay = weather._computeIsDay(weather.lastOwmIcon)
            if (nextIsDay !== weather.isDay) {
                weather.isDay = nextIsDay
                const mapped = weather._mapOwmCode(weather.currentOwmId, weather.isDay)
                weather.updateWeatherIcon(weather.currentOwmId, weather.isDay)
                weather.iconCode = mapped.icon
            }
        }
    }

    onUnitChanged: refresh()

    Connections {
        target: UserSettings.Weather
        function onApiKeyChanged() { weather.refresh() }
    }

    Connections {
        target: Location
        function onReadyChanged() {
            if (Location.ready) weather.refresh()
        }
        function onLatitudeChanged() { weather._coordinatesChanged() }
        function onLongitudeChanged() { weather._coordinatesChanged() }
    }

    Timer {
        id: coordinatesDebounce
        interval: 400
        repeat: false
        onTriggered: weather.refresh()
    }

    function _coordinatesChanged() {
        if (Location.ready)
            coordinatesDebounce.restart()
    }

    Timer {
        interval: UserSettings.Weather.pollInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: weather.refresh()
    }
}
