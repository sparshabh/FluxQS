//@ pragma IconTheme WhiteSur-dark

import QtQuick
import Quickshell
import qs.Services
import qs.Modules.Bar

// Shell entry point.
ShellRoot {
    
    Bar{}

    FontLoader { id: googleSansFlex; source: Qt.resolvedUrl("Assets/Fonts/GoogleSansFlexVariable.ttf") }
    FontLoader { id: jetBrainsMono; source: Qt.resolvedUrl("Assets/Fonts/JetBrainsMono-Variable.ttf") }
    FontLoader { id: jetBrainsMonoItalic; source: Qt.resolvedUrl("Assets/Fonts/JetBrainsMono-Italic-Variable.ttf") }
    FontLoader { id: materialSymbolsRounded; source: Qt.resolvedUrl("Assets/Fonts/MaterialSymbolsRoundedVariable.ttf") }
}
