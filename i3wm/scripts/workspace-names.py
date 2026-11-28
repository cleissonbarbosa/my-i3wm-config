#!/usr/bin/env python3
"""Dynamic workspace names: "<number> <icons of the apps on it>".

An empty workspace keeps the label from the i3 config ("1 󰆍", the `set $wsN`
lines); as soon as it holds windows it is renamed after them, e.g. "3 󰨞 󰙴"
for VS Code + Claude. Every binding uses `workspace number $wsN`, which
matches on the leading digits only, so the keys keep working whatever the
label says.

Event-driven over i3 IPC (window new/close/move), no polling. Started by
workspace-names.sh from the i3 config.
"""
import re

import i3ipc

# WM_CLASS (the "class" part, lower-cased) -> Nerd Font glyph. Codepoints are
# the Material Design (nf-md-*) set shipped in JetBrainsMono Nerd Font.
ICONS = {
    # terminals
    "org.wezfurlong.wezterm": "\U000F018D",  # md-console
    "wezterm": "\U000F018D",
    "gnome-terminal-server": "\U000F018D",
    "kitty": "\U000F018D",
    "alacritty": "\U000F018D",
    "xterm": "\U000F018D",
    "dropdown-terminal": "\U000F018D",
    # browsers
    "brave-browser": "\U000F059F",  # md-web
    "google-chrome": "\U000F02AF",  # md-google_chrome
    "chromium": "\U000F02AF",
    "chromium-browser": "\U000F02AF",
    "firefox": "\U000F0239",  # md-firefox
    # development
    "com.microsoft.vscode": "\U000F0A1E",  # md-microsoft_visual_studio_code
    "code": "\U000F0A1E",
    "com.anthropic.claude": "\U000F0674",  # md-creation
    "postman": "\U0000E86B",  # dev-postman
    "dbeaver": "\U000F01BC",  # md-database
    # chat / meetings
    "com.slack.slack": "\U000F04B1",  # md-slack
    "slack": "\U000F04B1",
    "discord": "\U000F066F",  # md-discord
    "telegramdesktop": "\U0000F2C6",  # fa-telegram
    "whatsapp": "\U000F05A3",  # md-whatsapp
    "zoom": "\U000F0567",  # md-video
    "microsoft teams - preview": "\U000F02BB",  # md-microsoft_teams
    "teams-for-linux": "\U000F02BB",
    # remote desktop
    "org.remmina.remmina": "\U000F08B9",  # md-remote_desktop
    "remmina": "\U000F08B9",
    "rustdesk": "\U000F08B9",
    # games
    "steam": "\U000F04D3",  # md-steam
    "gamescope": "\U000F0297",  # md-gamepad_variant
    "lutris": "\U000F0297",
    "heroic": "\U000F0297",
    # media
    "spotify": "\U000F04C7",  # md-spotify
    "mpv": "\U000F0ECF",  # md-television_play
    "vlc": "\U000F0ECF",
    "totem": "\U000F0ECF",
    "obs": "\U000F044B",  # md-record_rec
    "com.obsproject.studio": "\U000F044B",
    "gimp": "\U000F02E9",  # md-image
    "gimp-2.10": "\U000F02E9",
    "inkscape": "\U000F02E9",
    "org.gnome.loupe": "\U000F02E9",
    "eog": "\U000F02E9",
    "blender": "\U000F00AB",  # md-blender_software
    # office / files / system
    "libreoffice": "\U000F0219",  # md-file_document
    "soffice": "\U000F0219",
    "evince": "\U000F0219",
    "org.gnome.evince": "\U000F0219",
    "thunderbird": "\U000F01EE",  # md-email
    "org.gnome.nautilus": "\U000F024B",  # md-folder
    "nautilus": "\U000F024B",
    "thunar": "\U000F024B",
    "gnome-control-center": "\U000F0493",  # md-cog
    "pavucontrol": "\U000F057E",  # md-volume_high
    "gnome-calculator": "\U000F00EC",  # md-calculator
    "spectacle": "\U000F0100",  # md-camera
}

# Classes that need a pattern rather than an exact name.
ICON_PATTERNS = [
    (re.compile(r"^steam_app_\d+$"), "\U000F0297"),  # md-gamepad_variant
    (re.compile(r"^libreoffice"), "\U000F0219"),
    # scratchpad apps (scratch.sh) that end up tiled somewhere
    (re.compile(r"^scratch-"), "\U000F018D"),
]

DEFAULT_ICON = "\U000F08C6"  # md-application
MAX_ICONS = 4

WS_DEFINITION = re.compile(r'^\s*set\s+\$ws\d+\s+"(\d+)(?:\s+([^"]*))?"', re.M)


def icon_for(window_class):
    cls = (window_class or "").lower()
    if cls in ICONS:
        return ICONS[cls]
    for pattern, icon in ICON_PATTERNS:
        if pattern.search(cls):
            return icon
    return DEFAULT_ICON


def base_labels(i3):
    """{number: "N icon"} from the `set $wsN "N icon"` lines of the live config."""
    labels = {}
    for match in WS_DEFINITION.finditer(i3.get_config().config):
        num = int(match.group(1))
        labels[num] = f"{num} {match.group(2)}".strip() if match.group(2) else str(num)
    return labels


def windows_of(con):
    """Client windows under a container, tiling and floating, in tree order."""
    stack = [con]
    while stack:
        node = stack.pop(0)
        if node.window is not None and node.type in ("con", "floating_con"):
            yield node
        stack[0:0] = list(node.nodes) + list(node.floating_nodes)


def wanted_name(workspace, labels):
    icons = []
    for window in windows_of(workspace):
        icon = icon_for(window.window_class)
        if icon not in icons:
            icons.append(icon)
    num = workspace.num
    if not icons:
        return labels.get(num, str(num))
    return f"{num} {' '.join(icons[:MAX_ICONS])}"


def quote(name):
    return '"' + name.replace("\\", "\\\\").replace('"', '\\"') + '"'


class WorkspaceNamer:
    def __init__(self):
        self.i3 = i3ipc.Connection(auto_reconnect=True)
        self.labels = base_labels(self.i3)

    def refresh(self, *_):
        tree = self.i3.get_tree()
        existing = {ws.name for ws in tree.workspaces()}
        for workspace in tree.workspaces():
            # Named-only workspaces (num -1) and the scratchpad are left alone.
            if workspace.num is None or workspace.num < 0:
                continue
            name = wanted_name(workspace, self.labels)
            if name == workspace.name or name in existing:
                continue
            self.i3.command(f"rename workspace {quote(workspace.name)} to {quote(name)}")
            existing.discard(workspace.name)
            existing.add(name)

    def reload_labels(self, *_):
        # $mod+Shift+c may have changed the `set $wsN` lines.
        self.labels = base_labels(self.i3)
        self.refresh()

    def run(self):
        for event in ("window::new", "window::close", "window::move"):
            self.i3.on(event, self.refresh)
        self.i3.on("workspace::reload", self.reload_labels)
        self.refresh()
        self.i3.main()


if __name__ == "__main__":
    WorkspaceNamer().run()
