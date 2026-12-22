pragma Singleton

import QtQuick
import Quickshell

import qs.Settings.User as UserSettings

Singleton {
    id: location

    property string city: ""
    property string region: ""
    property string country: ""
    property real latitude: 0.0
    property real longitude: 0.0
    property string timezone: {
        try {
            return Intl.DateTimeFormat().resolvedOptions().timeZone || "UTC"
        } catch (e) {
            return "UTC"
        }
    }
    property bool ready: false
    property bool loading: false
    property string error: ""

    function setCoordinates(lat, lon, labelCity) {
        latitude = Number(lat)
        longitude = Number(lon)
        if (labelCity) city = labelCity
        error = ""
        ready = true
    }

    // Apply a manually configured location. Returns true when it took over.
    function applyUserSettings() {
        const cfg = UserSettings.Location
        if (!cfg.manual) return false
        if (cfg.latitude === 0 && cfg.longitude === 0) return false

        setCoordinates(cfg.latitude, cfg.longitude, cfg.city)
        region = cfg.region
        country = cfg.country
        loading = false
        return true
    }

    function _useFallback() {
        if (ready) return

        const cfg = UserSettings.Location
        if (cfg.fallbackLatitude !== 0 || cfg.fallbackLongitude !== 0) {
            setCoordinates(cfg.fallbackLatitude, cfg.fallbackLongitude, cfg.fallbackCity)
        } else {
            ready = false
        }
    }

    function refresh() {
        if (applyUserSettings()) return
        if (loading) return
        loading = true
        error = ""

        const xhr = new XMLHttpRequest()
        xhr.open("GET", "https://ipwho.is/")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            loading = false

            if (xhr.status !== 200) {
                error = "Location request failed (HTTP " + xhr.status + ")"
                location._useFallback()
                return
            }

            try {
                const data = JSON.parse(xhr.responseText)
                if (data.success === false) {
                    error = data.message || "Location lookup failed"
                    location._useFallback()
                    return
                }
                city = data.city || ""
                region = data.region || ""
                country = data.country || ""
                latitude = Number(data.latitude) || 0.0
                longitude = Number(data.longitude) || 0.0
                if (data.timezone && data.timezone.id) {
                    timezone = data.timezone.id
                }
                ready = true
            } catch (e) {
                error = "Failed to parse location response"
                location._useFallback()
            }
        }
        xhr.send()
    }

    Connections {
        target: UserSettings.Location

        function onManualChanged() { location._configChanged() }
        function onLatitudeChanged() { location._configChanged() }
        function onLongitudeChanged() { location._configChanged() }
        function onCityChanged() { location._configChanged() }
        function onRegionChanged() { location._configChanged() }
        function onCountryChanged() { location._configChanged() }
    }

    function _configChanged() {
        if (UserSettings.Location.manual)
            applyUserSettings()
        else
            refresh()
    }

    Timer {
        interval: UserSettings.Location.refreshInterval
        running: !UserSettings.Location.manual && UserSettings.Location.refreshInterval > 0
        repeat: true
        onTriggered: location.refresh()
    }

    Component.onCompleted: {
        if (applyUserSettings()) return
        if (UserSettings.Location.detectOnStartup)
            refresh()
        else
            _useFallback()
    }
}
