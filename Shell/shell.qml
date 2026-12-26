//@ pragma IconTheme WhiteSur-dark

import QtQuick
import Quickshell
import qs.Services
import qs.Modules.Bar
import qs.Modules.Launcher
import qs.Modules.Desktop as DesktopMod
import qs.Modules.Osd
import qs.Modules.Notifications
import qs.Modules.Shell

// Shell entry point.
ShellRoot {
    readonly property int _notifCount: Notifications.items.count
    id: shell
    
    Launcher { id: launcher }

    Bar {
        onToggleLauncher: launcher.toggle()
        visible: startupCeremony.shellUiVisible
    }
    DesktopMod.Widgets {
        visible: startupCeremony.shellUiVisible
    }

    readonly property string fontDir: "file://" + Quickshell.shellDir + "/Assets/Fonts/"

    FontLoader { id: googleSansFlex; source: shell.fontDir + "GoogleSansFlexVariable.ttf" }
    FontLoader { id: jetBrainsMono; source: shell.fontDir + "JetBrainsMono-Variable.ttf" }
    FontLoader { id: jetBrainsMonoItalic; source: shell.fontDir + "JetBrainsMono-Italic-Variable.ttf" }
    FontLoader { id: materialSymbolsRounded; source: shell.fontDir + "MaterialSymbolsRoundedVariable.ttf" }

    Startup {
        id: startupCeremony
    }
    Osd {
    }
    Notifications {
        ceremonySuppressed: !startupCeremony.shellUiVisible || launcher.muted
    }
}
