pragma Singleton

import QtQuick
import Quickshell

// Helpers for the mini-matugen colour pipeline. Used by Colors/generate.py
// conceptually; this singleton is also available to QML for ad-hoc parsing.
Singleton {
    id: root

    // Minimal TOML reader for the subset used by Colors/config.toml:
    // [section] headers and `key = "string" | true | false | number` pairs.
    function parseToml(tomlText) {
        const sections = {}
        let current = ""
        const lines = String(tomlText || "").split(/\r?\n/)

        for (let i = 0; i < lines.length; i++) {
            let line = lines[i].trim()
            if (!line || line.startsWith("#"))
                continue

            const header = line.match(/^\[([^\]]+)\]$/)
            if (header) {
                current = header[1].trim()
                if (!sections[current])
                    sections[current] = {}
                continue
            }

            const eq = line.indexOf("=")
            if (eq < 0 || !current)
                continue

            const key = line.slice(0, eq).trim()
            let raw = line.slice(eq + 1).trim()
            const hash = raw.indexOf("#")
            if (hash >= 0)
                raw = raw.slice(0, hash).trim()

            sections[current][key] = root._parseTomlValue(raw)
        }

        return { sections: sections }
    }

    function _parseTomlValue(raw) {
        if (raw.length >= 2 && ((raw[0] === '"' && raw[raw.length - 1] === '"')
                || (raw[0] === "'" && raw[raw.length - 1] === "'")))
            return raw.slice(1, -1)

        if (raw === "true")
            return true
        if (raw === "false")
            return false

        const num = Number(raw)
        if (!isNaN(num) && raw !== "")
            return num

        return raw
    }

    // Returns the parsed object, or null when the text is not valid JSON.
    function parseJson(jsonText) {
        try {
            return JSON.parse(String(jsonText || ""))
        } catch (e) {
            return null
        }
    }

    // Convert a flat { token: "#hex" } map into a QML colour singleton.
    function buildColorsQml(colorMap, useSingleton) {
        const entries = []
        const map = colorMap || {}
        for (const key in map) {
            if (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(key))
                continue
            const value = String(map[key])
            if (!/^#[0-9A-Fa-f]{3,8}$/.test(value))
                continue
            entries.push({ key: key, value: value })
        }

        // Convenience alias so both Colors.text and Colors.on_surface work.
        const has = k => entries.some(e => e.key === k)
        if (!has("text") && has("on_surface"))
            entries.push({ key: "text", value: map["on_surface"] })

        entries.sort((a, b) => a.key.localeCompare(b.key))

        const lines = []
        if (useSingleton)
            lines.push("pragma Singleton", "")
        lines.push("import QtQuick")
        if (useSingleton)
            lines.push("import Quickshell")
        lines.push("")
        lines.push(useSingleton ? "Singleton {" : "QtObject {")
        lines.push("    id: root")
        lines.push("")
        for (const entry of entries)
            lines.push('    property color ' + entry.key + ': "' + entry.value + '"')
        lines.push("}")
        lines.push("")
        return lines.join("\n")
    }
}
