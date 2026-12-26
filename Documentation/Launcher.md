# Hydrogen launcher

The launcher runs inside Hydrogen. Click **Search** on the bar to open it.
To use **Super + Space**, add a binding to your window manager and reload
its configuration. Remove any conflicting binding for that combination.

## Toggle command

For Hydrogen installed as the default Quickshell configuration, use
`qs ipc call launcher toggle`. For a checkout, run this from the repository
root to test the command, then use an absolute path in the binding.

```sh
qs -p "$PWD/Shell" ipc call launcher toggle
```

If Quickshell is available only through Nix, use
`nix shell nixpkgs#quickshell -c qs` in place of `qs`.
The running shell and IPC client must target the same configuration.

### Hyprland Lua

```lua
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
```

### Hyprland hyprlang

```ini
bind = SUPER, SPACE, exec, qs ipc call launcher toggle
```

### Sway

```ini
bindsym Mod4+space exec qs ipc call launcher toggle
```

### Niri

Inside the existing `binds` block, add the following line.

```kdl
Super+Space { spawn "qs" "ipc" "call" "launcher" "toggle"; }
```

## Controls

| Input | Action |
| --- | --- |
| Type in All | Search installed apps. The last result offers a DuckDuckGo search. |
| Tab / Shift + Tab | Change category and clear the query |
| ↑ / ↓ and Enter | Select and open a result |
| Ctrl + 1 through Ctrl + 9 | Activate a numbered result |
| Ctrl + K or an initial `>` | Open system actions |
| Right-click an app | Pin or unpin it. A new eighth pin replaces the last one. |
| Esc or click outside | Close |

On first use, Hydrogen suggests installed apps. The home view shows recent
launches once you open an app through the launcher. Pins and recents are
stored in `$XDG_CONFIG_HOME/Hydrogen/launcher.ini`, normally
`~/.config/Hydrogen/launcher.ini`.

## Optional tools

- Files searches home by filename with `fd`, respecting its default exclusions.
  Files and web results open with `xdg-open`.
- Clipboard uses an existing `cliphist` history and `wl-copy`. Hydrogen does
  not start a clipboard recorder.
- Lock requires a session locker listening for `loginctl lock-session`.
  Suspend uses `systemctl suspend`. Reload requires Hyprland and `hyprctl`.
- Power modes require `powerprofilesctl`. Region capture needs `slurp`,
  `grim` and `wl-copy` on a compatible compositor.
- Do Not Disturb suppresses Hydrogen notification popups for this session.
