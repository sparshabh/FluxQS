//@ pragma IconTheme WhiteSur-dark

import QtQuick
import Quickshell
import qs.Services
import qs.Modules.Bar
import qs.Modules.Desktop as DesktopMod
import qs.Modules.Osd
import qs.Modules.Notifications
import qs.Modules.Shell
import qs.Modules.Menus.AppLauncher

// Shell entry point.
ShellRoot {
    id: shell
    Component.onCompleted: { IPC.launcher = appLauncher; }
    
    Bar {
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
    FunctionKeys {
    }
    Osd {
        ceremonySuppressed: !startupCeremony.shellUiVisible
    }
    Launcher {
        id: appLauncher
    }
    Notifications {
        ceremonySuppressed: !startupCeremony.shellUiVisible
    }
}
