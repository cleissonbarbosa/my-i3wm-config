# My i3wm setup for Zorin OS

![i3wm Overview](./assets/img/i3wm-overview.png)

My personal configuration for i3 (i3-gaps), with Picom, i3status-rs, WezTerm and Rofi. A single theme switcher keeps i3, Rofi, Dunst, WezTerm, i3status-rs, Eww, GTK and the lock screen synchronized across Dracula, Gruvbox, Catppuccin Mocha, Tokyo Night and Nord. The installer symlinks configuration files into `~/.config` and `~/.local/bin` by default, so the repository stays the single source of truth (use `--copy` for standalone copies).

Picom v13 animations give every event its own motion: new windows pop in, switching workspaces rises and fades, the focused window glows in the theme accent, the dropdown terminal drops from the top of the screen. Workspace labels show the icons of the apps on them, and launching a game through GameMode quiets the desktop until it exits.

---

## Components

| Component            | Tool                                                    |
| -------------------- | --------------------------------------------------------|
| Window Manager       | [i3wm](https://i3wm.org/) (i3-gaps)                     |
| Terminal             | [WezTerm](https://wezterm.org/)                         |
| Status Bar           | [i3status-rs](https://github.com/greshake/i3status-rust)|
| Compositor           | [Picom](https://github.com/yshui/picom)                 |
| Launcher             | [Rofi](https://github.com/davatorium/rofi)              |
| Themes               | Dracula, Gruvbox, Catppuccin Mocha, Tokyo Night, Nord   |
| Wallpaper            | [feh](https://feh.finalrewind.org/) (random slideshow)  |
| Screenshot           | [Spectacle](https://apps.kde.org/spectacle/) (`kde-spectacle`) |
| Screen recording     | ffmpeg / x11grab via `screen-record.sh`                 |
| Lock Screen          | [i3lock-color](https://github.com/Raymo111/i3lock-color)|
| Notifications / OSD  | Dunst                                                  |
| Optional dashboard   | Eww                                                    |
| Clipboard history    | Greenclip                                              |
| Auto layout          | [autotiling](https://github.com/nwg-piotr/autotiling)   |
| Workspace labels     | `workspace-names.py` (app icons, i3ipc)                 |
| Game mode            | [Feral GameMode](https://github.com/FeralInteractive/gamemode) hooks |
| Network Notifications| nm-applet                                               |
| Font                 | [JetBrainsMono Nerd Font](https://www.nerdfonts.com/)   |

---

## Quick Installation

Clone the repository, then run the installer:

```bash
git clone https://github.com/cleissonbarbosa/my-i3wm-config.git
cd my-i3wm-config
chmod +x install.sh
./install.sh
```

Non-interactive mode with flags (examples):

```bash
# Apply everything and install dependencies (full default)
./install.sh --all --non-interactive

# Apply configs without dependencies
./install.sh --non-interactive --no-deps

# Copy files instead of symlinking (default is symlink)
./install.sh --non-interactive --no-deps --copy

# Customize directories
./install.sh --non-interactive --config-dir "$HOME/.config" --wallpaper-dir "$HOME/Pictures/desktop background"

# Install optional extras in non-interactive mode
./install.sh --all --non-interactive --with-gnome-settings --with-spectacle
```

### Dependencies

```bash
# i3 and utilities
sudo apt install git python3-i3ipc i3 xss-lock dex numlockx feh

# i3lock-color (required for the themed lock screen)
# The default i3lock does NOT support the customization options used in this config.
# Install i3lock-color: https://github.com/Raymo111/i3lock-color#installation

# Compositor
sudo apt install picom

# Terminal emulator
# Install WezTerm from the official instructions for your distro:
# https://wezterm.org/install/linux.html

# Launcher
sudo apt install rofi

# Status bar (i3status-rs), built from source with the pipewire feature — the
# privacy block's microphone/screen-capture driver is optional at compile time.
# See: https://github.com/greshake/i3status-rust#installation
sudo apt install libpipewire-0.3-dev libclang-dev
git clone https://github.com/greshake/i3status-rust && cd i3status-rust
cargo install --path . --features pipewire --locked

# Volume and media control (wpctl comes with WirePlumber/PipeWire; pactl
# drives the eww volume slider)
sudo apt install wireplumber playerctl pulseaudio-utils

# Notifications, history, calculator clipboard and lock-screen cache
sudo apt install dunst jq xclip imagemagick

# Brightness control
sudo apt install light

# Clipboard history (the installer downloads the static binary)
# https://github.com/erebe/greenclip/releases

# Auto split direction, workspace save/restore and emoji picker
# The installer creates an isolated venv under ~/.local/share/my-i3wm-config.
# xdo lets i3-resurrect restore onto a workspace that already has windows.
sudo apt install python3-venv xdo

# Game mode hooks (DND, hidden bar, paused slideshow while a game runs)
sudo apt install gamemode

# Optional control-center dashboard (Eww)
# Build/install Eww separately, then the installer applies eww/ to ~/.config/eww.
# Native build dependencies on Ubuntu/Zorin:
sudo apt install libgtk-3-dev libgtk-layer-shell-dev libdbusmenu-gtk3-dev
# https://elkowar.github.io/eww/

# Network
sudo apt install network-manager-gnome

# GNOME Settings (optional, for $mod+Shift+s)
sudo apt install gnome-control-center

# Screenshot
# Both extras are required and neither is a dependency of kde-spectacle:
#   qml-module-qtquick-shapes  without it the region selector never appears
#                              (Spectacle just exits silently)
#   breeze-icon-theme          without it the annotation toolbar has no icons
#                              (KIconThemes defaults to "breeze")
sudo apt install kde-spectacle qml-module-qtquick-shapes breeze-icon-theme

# Screen recording (Spectacle cannot record; screen-record.sh uses x11grab)
sudo apt install ffmpeg

# Browsers
# Install Brave and/or Google Chrome manually

# Fonts (required for icons and text in the bar)
# The installer downloads JetBrainsMono Nerd Font to ~/.local/share/fonts automatically.
# Manual install: https://www.nerdfonts.com/font-downloads
```

### Applying the Configurations Manually

The installer symlinks everything for you, but the manual equivalent is:

```bash
# Clone the repository
git clone https://github.com/cleissonbarbosa/my-i3wm-config.git
cd my-i3wm-config

# Symlink configuration files (repository stays the source of truth)
mkdir -p ~/.config/i3 ~/.config/i3status ~/.config/picom ~/.config/dunst \
  ~/.config/rofi ~/.local/bin
ln -sn "$PWD/i3wm/config" ~/.config/i3/config
ln -sn "$PWD/i3wm/scripts" ~/.config/i3/scripts
ln -sn "$PWD/i3wm/i3status/config.toml" ~/.config/i3status/config.toml
ln -sn "$PWD/picom/picom.conf" ~/.config/picom/picom.conf
ln -sn "$PWD/wezterm/.wezterm.lua" ~/.wezterm.lua
ln -sn "$PWD/eww" ~/.config/eww
ln -sn "$PWD/gamemode/gamemode.ini" ~/.config/gamemode.ini

# Rofi and desktop helper scripts (all executables live in ~/.local/bin)
ln -sn "$PWD/rofi/rofi_launcher.sh" ~/.local/bin/rofi_launcher.sh
ln -sn "$PWD/rofi/rofi_sudo_launcher.sh" ~/.local/bin/rofi_sudo_launcher.sh
ln -sn "$PWD/rofi/rofi-askpass" ~/.local/bin/rofi-askpass
ln -sn "$PWD/rofi/rofi_powermenu.sh" ~/.local/bin/rofi_powermenu.sh
ln -sn "$PWD/rofi/rofi_confirm.sh" ~/.local/bin/rofi_confirm.sh
ln -sn "$PWD/rofi/rofi_calc.sh" ~/.local/bin/rofi_calc.sh
ln -sn "$PWD/rofi/rofi_clipboard.sh" ~/.local/bin/rofi_clipboard.sh
ln -sn "$PWD/rofi/rofi_wifi.sh" ~/.local/bin/rofi_wifi.sh
ln -sn "$PWD/rofi/rofi_keybinds.sh" ~/.local/bin/rofi_keybinds.sh
ln -sn "$PWD/dunst/dunst-history.sh" ~/.local/bin/dunst-history.sh
ln -sn "$PWD/dunst/dunst-dnd.sh" ~/.local/bin/dunst-dnd.sh
ln -sn "$PWD/themes/theme-switcher.sh" ~/.local/bin/theme-switcher.sh

# Generate the active Rofi/Dunst/theme files (without restarting the session)
./themes/theme-switcher.sh dracula --no-reload
```

Reload i3 with `$mod+Shift+r`.

---

## WezTerm

The repository now includes my WezTerm config in `wezterm/.wezterm.lua`.

Highlights:

- no title bar or tab bar
- thin split line and a small padding, so picom's 12px corner radius does not
  clip the glyphs in the corner rows
- JetBrainsMono Nerd Font, the same patched build the bar and Rofi use, so
  prompt/starship icons render inside the terminal too
- palette loaded from the active desktop theme and reloaded automatically
- pane navigation with `Alt + Arrow keys`
- pane splitting with `Alt+e` and `Alt+o`
- pane close with `Alt+w`

The installer links this file to `~/.wezterm.lua` by default.

---

## Keyboard Shortcuts

> **Mod key** = `Super` (Windows key)

### General

| Shortcut           | Action                         |
| ------------------ | -------------------------------|
| `$mod + Return`    | Open terminal                  |
| `$mod + Shift+q`   | Close focused window           |
| `$mod + d`         | Open Rofi (launcher)           |
| `$mod + Shift+d`   | Open Rofi with sudo            |
| `$mod + p`         | Open power menu                |
| `$mod + Shift+v`   | Open clipboard history         |
| `$mod + equal`     | Open calculator                |
| `$mod + period`    | Open emoji picker              |
| `$mod + Shift+t`   | Select and apply a color theme |
| `$mod + o`         | Toggle the Eww dashboard       |
| `$mod + t`         | Toggle dropdown terminal       |
| `$mod + x`         | Toggle btop scratchpad         |
| `$mod + z`         | Toggle notes scratchpad (`nvim ~/notas.md`) |
| `$mod + F9/F10`    | Save/restore current workspace (by number) |
| `$mod + Escape`    | Lock screen                    |
| `$mod + Shift+s`   | Open GNOME Settings            |
| `$mod + Shift+n`   | Re-show last notification      |
| `$mod + Shift+h`   | Notification history (rofi)    |
| `$mod + Shift+,`   | Toggle do-not-disturb (dunst)  |
| `$mod + Shift+i`   | Wi-Fi picker (nmcli + rofi)    |
| `$mod + F1`        | Searchable keybinding cheat sheet |
| `$mod + F5`        | Skip to the next wallpaper     |
| `$mod + Shift+b`   | Hide/show the bar              |
| `$mod + Shift+c`   | Reload i3 configuration        |
| `$mod + Shift+r`   | Restart i3 (preserve session)  |
| `$mod + Shift+e`   | Exit i3                        |

### Navigation

| Shortcut                  | Action                                 |
| ------------------------- | -------------------------------------- |
| `$mod + j/k/l/ç`          | Focus left/down/up/right               |
| `$mod + Arrows`           | Focus left/down/up/right               |
| `$mod + Shift + j/k/l/ç`  | Move window left/down/up/right         |
| `$mod + Shift + Arrows`   | Move window left/down/up/right         |
| `$mod + 1-9,0`            | Switch to workspace 1-10               |
| `$mod + Shift + 1-9,0`    | Move window to workspace 1-10          |
| `$mod + Tab`              | Back and forth between workspaces      |
| `$mod + Shift + minus`    | Move window to scratchpad              |
| `$mod + minus`            | Show/cycle scratchpad windows          |

### Dual monitor

| Shortcut                        | Action                                     |
| ------------------------------- | ------------------------------------------ |
| `$mod + Ctrl + j/ç`             | Focus the left/right monitor               |
| `$mod + Ctrl + Left/Right`      | Focus the left/right monitor               |
| `$mod + Ctrl + Shift + j/ç`     | Move the window to the other monitor       |
| `$mod + Ctrl + < / >`           | Move the whole workspace to the other monitor |
| `$mod + Ctrl + Up/Down`         | Previous/next workspace on this monitor    |
| `$mod + Shift + y`              | Sticky: keep a floating window on every workspace |

### Layout

| Shortcut              | Action                         |
| --------------------- | ------------------------------ |
| `$mod + h`            | Split horizontal               |
| `$mod + v`            | Split vertical                 |
| `$mod + f`            | Fullscreen                     |
| `$mod + s`            | Layout stacking                |
| `$mod + w`            | Layout tabbed                  |
| `$mod + e`            | Layout toggle split            |
| `$mod + Shift+Space`  | Toggle tiling/floating         |
| `$mod + Space`        | Toggle focus tiling/floating   |
| `$mod + r`            | Resize mode                    |
| `$mod + Shift+g`      | Interactive gaps mode         |

New windows pick their split direction automatically ([autotiling](https://github.com/nwg-piotr/autotiling)), so `$mod+h` / `$mod+v` are only needed to override it.

### Applications

| Shortcut     | Action                |
| ------------ | --------------------- |
| `$mod + b`   | Open Brave Browser    |
| `$mod + c`   | Open Google Chrome    |
| `Print`      | Screenshot: region selector (Spectacle) |
| `Shift + Print` | Whole desktop to the clipboard |
| `Ctrl + Print`  | Monitor under the cursor to the clipboard |
| `Alt + Print`   | Focused window to the clipboard |
| `$mod + Print`  | Start/stop recording the focused monitor (~/Videos) |
| `$mod + Shift + Print` | Start/stop recording the whole desktop |

Recording is ffmpeg/x11grab driven by `screen-record.sh`; the same key starts and
stops it. Add `--audio` to the binding to capture desktop sound too.

> **If a `Print` shortcut opens Spectacle instead of running its binding**, KDE's
> `kglobalaccel5` is stealing the key. Spectacle registers Plasma's default global
> shortcuts (`Print`, `Shift+Print`, `Meta+Print`, `Meta+Shift+Print`,
> `Meta+Ctrl+Print`) and the daemon grabs them at the X level, so i3 never sees the
> press. Taking a screenshot re-activates the daemon over D-Bus, so killing it is
> not enough. Disable the shortcuts in `~/.config/kglobalshortcutsrc` by setting the
> first field of every key under `[org.kde.spectacle.desktop]` to `none`
> (`Foo=none,Meta+Print,...` keeps the default recorded as user-disabled), then
> reload i3 so it can grab the freed keys. Worth checking the other sections of that
> file too: Dolphin's `Meta+E` and the emoji picker's `Meta+.` collide with
> `$mod+e` and `$mod+period` here.

### Media and Hardware

Volume is controlled with `wpctl` (WirePlumber/PipeWire), in 5% steps capped at 100%. Volume and brightness changes display a Dunst progress-bar OSD.

| Shortcut                 | Action                    |
| ------------------------ | ------------------------- |
| `XF86AudioRaiseVolume`   | Increase volume (+5%)     |
| `XF86AudioLowerVolume`   | Decrease volume (-5%)     |
| `XF86AudioMute`          | Mute/unmute               |
| `XF86AudioMicMute`       | Mute/unmute microphone    |
| `XF86AudioPlay`          | Play/Pause                |
| `XF86AudioNext`          | Next track                |
| `XF86AudioPrev`          | Previous track            |
| `XF86AudioStop`          | Stop playback             |
| `XF86MonBrightnessUp`    | Increase brightness (+5)  |
| `XF86MonBrightnessDown`  | Decrease brightness (-5)  |

`brightness-osd.sh` picks a backend automatically, because `light` silently does nothing on a desktop that has no `/sys/class/backlight` controller:

| Backend    | When it is used                              | What it changes                    |
| ---------- | -------------------------------------------- | ---------------------------------- |
| `light`    | a real backlight exists (laptop panels)      | the panel backlight                |
| `ddcutil`  | installed and DDC/CI answers                 | the monitor backlight over the cable |
| `xrandr`   | fallback, always available                   | software gamma (dims the image)    |

For real hardware brightness on desktop monitors, install `ddcutil`, load `i2c-dev` and add yourself to the `i2c` group; the script picks it up on its own. Force a backend with `BRIGHTNESS_BACKEND=xrandr`.

---

## Monitor Setup

Dual-monitor setup with both at **1920x1080 @ 144Hz**, configured with a single `xrandr` call:

- **DP-0** — Left monitor (primary, with tray)
- **DP-4** — Right monitor

Workspaces are pinned to monitors: odd workspaces on DP-0, even ones on DP-4 (each falls back to the other output on single-monitor sessions).

> Adjust the output names (`DP-0`, `DP-4`) according to your hardware using `xrandr --query`.

---

## Status Bar (i3status-rs)

Position: **top** | Theme: follows the active rice | Icons: **material-nf** (Nerd Font glyphs, provided by JetBrainsMono Nerd Font)

Every theme gives all blocks the bar's own `$barBackground` (alpha included) and carries a block's state (info, good, warning, critical) in its text colour, so the bar is one flat surface from the workspaces to the tray. i3bar paints a block's background over the bar without blending: `#00000000` does not let the bar show through, it punches a black box into it, and a coloured pill behind only the blocks that happened to be in a state read as stray arrows. There is no separator glyph; blocks are spaced by their own padding.

The bar is 28px tall with 8px of padding at each end. That height is assumed elsewhere: the solo-window rule in `picom/picom.conf`, `offset` in `dunst/dunstrc.base`, the dashboard's `y` in `eww/eww.yuck` and the picture-in-picture rule in `i3wm/config`. Dunst and the dashboard are also inset by 10px, the value of `gaps inner` (`gaps outer` is 0, so windows sit 10px from the screen edge and from each other): a notification lines up with the corner of the tiled window under it, and the three numbers should change together.

### Configured Blocks

Blocks are ordered left to right; most of them respond to clicks. Media controls are not in the bar: the Eww dashboard (`$mod+o`, or a click on the clock) has the now-playing card with album art and prev / play-pause / next.

The bar only shows what is worth a glance: a block with nothing to report (no pending updates, a disk with room to spare) stays out of it, and the detail behind a number is one click away.

| Block         | Information                                      | Click                       |
| ------------- | ------------------------------------------------ | --------------------------- |
| `packages`    | Pending apt updates, hidden while there are none | Left: run `apt upgrade`     |
| `custom` (×3) | Free space on `/home`, the secondary SSD and `/`: each one appears only while it is under 20% free (red under 10%), and the SSD only while mounted (`disk-free.sh --low-only`) | Left: open the folder |
| `memory`      | RAM in use (alert at 70%, critical at 90%)       | Left: `btop` / Right: used, total and percentage |
| `cpu`         | CPU utilization                                  | Left: `btop` / Right: adds the frequency |
| `nvidia_gpu`  | NVIDIA GPU usage and temperature                 | Left: `watch nvidia-smi`    |
| `net`         | Download speed (auto-detected interface)         | Left: Wi-Fi picker / Right: nm-connection-editor / Middle: adds the upload speed |
| `weather`     | Temperature (via Met.no, auto-location)          | Left: adds the conditions and the place |
| `sound`       | Audio volume                                     | Right: `pavucontrol`        |
| `privacy`     | Capture in progress: microphone, output audio, PipeWire screen capture, webcam (v4l + pipewire); hidden otherwise | Left/Right: switch between icons only and who captures what |
| `custom`      | Site sharing the screen from Brave/Chrome (e.g. `meet.google.com`), hidden otherwise (`screen-share.sh`) | — |
| `notify`      | Do-not-disturb state and pending count           | Left: toggle DND / Right: history |
| `pomodoro`    | Pomodoro timer, breaks announced through Dunst   | Left: start (scroll to set lengths, click to confirm) / pause; Middle: stop |
| `time`        | Date and time, without seconds (format `seg 01 jan 14:30`); a ticking clock redraws the frosted bar on both monitors every second | Left: toggle the Eww dashboard |
| `custom`      | Power button                                     | Left: the Rofi power menu (same as `$mod+p`) |

The `[theme]` section is spliced in by `theme-switcher.sh` between the `# >>> i3status theme` markers, so it must not be edited by hand.

The `privacy` block's `pipewire` driver is an optional compile-time feature: an i3status-rs built without `--features pipewire` shows "Configuration error" for that block (drop the pipewire driver entry to keep only the webcam part). pavucontrol is excluded because its level meters record every source while its window is open; `exclude_input` matches the stream's node name, which for PulseAudio clients is the translated application name, hence both the English and the pt_BR entries.

Screen sharing from a browser needs its own block: on X11, Chromium-based browsers read the screen straight from the X server (XShm) and only use PipeWire under Wayland, so the privacy block never sees a Meet presentation. `screen-share.sh` watches i3's window events for the browser's own "*site* is sharing your screen" bar — a top-level window with no WM_CLASS and a translated title (English and pt_BR are matched) — and shows the site while it exists. It re-sends its state once a minute, so a copy orphaned by an i3status-rs restart notices the closed pipe and exits.

If the pipewire bindings fail to build with `'stdbool.h' file not found`, bindgen is missing clang's builtin headers: install `libclang-dev`, or point it at GCC's copy for that build with `BINDGEN_EXTRA_CLANG_ARGS="-I/usr/lib/gcc/x86_64-linux-gnu/13/include"`.

After replacing the binary, reload with `$mod+Shift+r` (i3 restart) rather than `pkill -USR2 i3status-rs`: the in-place restart re-executes the path of the *running* binary, which no longer exists once it has been replaced.

---

## Picom (Compositor)

Note: I am using Picom v13 compiled locally — this version includes animation support that improves transitions and visual effects.

| Effect              | Configuration                                          |
| ------------------- | ------------------------------------------------------ |
| Animations          | Per event, see below                                   |
| Backend             | glx                                                    |
| Shadows             | Centred halo (radius 12px, opacity 0.45), cropped per monitor |
| Focus glow          | The focused window's shadow takes the theme accent, cross-faded in 0.3s |
| Fading              | Enabled (delta: 4ms)                                   |
| Inactive windows    | Dimmed 6% (a 1% opacity change was invisible and forced a full blend) |
| Frame Opacity       | 100% (98% only blended the 2px border for no visible gain) |
| Rounded Corners     | 12px (needs an i3 border of 4px — see below)            |
| Background Blur     | `dual_kawase` strength 5, enabled per window           |
| Dithering           | Enabled (removes NVIDIA banding on blur/shadow gradients) |
| VSync               | Enabled                                                |
| Fullscreen          | Unredirected after 3s so games bypass the compositor   |
| Corners             | Squared when a window fills the work area (see below)  |
| App-drawn menus     | Never blurred or rounded (see below)                   |

### Animations

picom v13 separates *open/close* (a window is created or destroyed) from *show/hide* (an existing window is mapped again or unmapped — what i3 does on every workspace switch, tab switch and scratchpad toggle), so each gets its own motion:

| Event                         | Animation                                                   |
| ----------------------------- | ----------------------------------------------------------- |
| New window                    | Pops in from 90% with a slight overshoot (0.26s)            |
| Closed window                 | Shrinks and fades (0.14s — closing is quicker than opening) |
| Workspace / tab switch        | Incoming windows rise 28px while fading in (0.2s); outgoing ones fade out (0.08s) |
| Tiling reflow                 | `geometry-change` (0.2s)                                    |
| Focus change                  | Shadow colour cross-fades to/from the theme accent (0.3s)   |
| Dropdown terminal, scratchpads| Fly in from the top edge of the screen, fly back up         |
| Rofi                          | Short pop that drops 14px into place                        |
| Eww dashboard                 | Unrolls downward from the bar                               |
| Dunst                         | Slides in from the right edge                               |
| Menus                         | 0.10s appear / 0.08s disappear                              |

A new trigger interrupts a running animation unless it is listed in `suppressions`. A window gets focus a frame after it is mapped, which changes its shadow colour, so the open animation suppresses the colour and opacity triggers; without that the pop was cut short. The same interruption is why the old flashfocus daemon was dropped: its opacity flash on focus cut every open animation, and the accent glow gives the same cue without a separate process.

The glow colour lives between the `# >>> picom theme` markers and is rewritten by `theme-switcher.sh` from `themes/<name>/picom.conf`. picom watches its own config file and reloads itself on that write (and on any edit), so neither a theme switch nor an i3 reload restarts it anymore; to load a new picom binary, `pkill -x picom` and reload i3.

Blur is off by default and switched on only for the surfaces that are translucent: the i3bar, Rofi, Dunst, Eww and WezTerm. Opaque windows have nothing to blur, so they cost nothing. The translucency itself comes from the theme (`$barBackground` in `themes/<name>/i3.conf`, the `bg` alpha in `rofi.rasi`, the `background` alpha in `dunst.conf`) — make those opaque again and the blur simply disappears.

A window that is alone on its workspace gets no gaps (`smart_gaps`) and no border (`smart_borders`), so it sits flush against the screen edges — rounding it there bites a corner out of the picture. Picom squares those corners by matching the geometry of the full work area (`width = 1920` and either `1052px` below the bar or `1080px` with the bar hidden). Only a solo window can be that size: as soon as it shares the workspace the gaps shrink it to 1910px or less, so tiled splits and floating windows keep their 8px radius. Adjust those numbers in `picom/picom.conf` if you change resolution or bar height.

If fullscreen alt-tabbing ever flickers, set `unredir-if-possible = false` back in `picom/picom.conf`.

### Corner radius and border width are coupled

Picom masks the whole composited window — i3's border included — with a rounded
rectangle. Along the corner arc that mask eats every ring thinner than
`radius * (1 - 1/sqrt(2))`, so a border below that threshold simply disappears
across each corner and leaves a dark notch. With `corner-radius = 8` the
threshold is 2.3px, which is why `default_border` is `pixel 3`. Measured on the
dropdown terminal:

| Radius | Border | Corner arc          |
| ------ | ------ | ------------------- |
| 12     | 2px    | broken over 5 rows  |
| 12     | 3px    | broken over 2 rows  |
| 12     | 4px    | continuous          |
| 8      | 2px    | broken over 2 rows  |
| 8      | 3px    | continuous          |

Change one and the other has to follow. Clearing the threshold by a hair is not
enough either: 3px with a 10px radius leaves the line about a tenth of a pixel
thick at the corner. `default_border` only applies to windows created
afterwards, so existing ones keep their old width until the next login.

The 8px radius is for application windows. Rofi, Dunst and the Eww dashboard
draw 12px corners of their own, and each has a rule in `picom/picom.conf` giving
it the same radius so its shadow and blur follow the shape it draws.

Chromium-family menus (Brave, Chrome, Electron) and GTK menus with client-side
decorations draw their own rounded corners and drop shadow *inside* the window,
so the X window is larger than the menu you see and the surrounding margin is
transparent. Blurring or rounding that window frosts the margin too, which shows
up as a translucent blurred border floating around every menu. Those windows are
therefore excluded from blur, rounding and the popup opacity — the app already
drew the decoration.

> All per-window behavior (shadow/corner exclusions, window-type opacity) lives in the unified `rules` block — since picom v12, legacy options like `wintypes` and `shadow-exclude` are ignored when `rules` is set.

---

## Wallpaper

The `wallpaper-slideshow.sh` script (in `~/.config/i3/scripts/`) uses feh to change the wallpaper every **20 minutes**, randomly selecting from the `~/Pictures/desktop background/` folder. It guards against duplicate instances and can be customized via the `WALLPAPER_DIR` and `WALLPAPER_INTERVAL` environment variables.

**Per-theme wallpapers:** create a sub-folder named after a theme (for example `~/Pictures/desktop background/nord/`) and, while that theme is active, the slideshow only draws from it. `theme-switcher.sh` asks the slideshow for a new picture right after a switch, so the wallpaper changes together with the colours. Themes without a folder (or with an empty one) keep using the whole collection. The folder can hold symlinks instead of copies (`ln -s ../picture.png nord/`), so one picture can belong to several themes.

The bundled collection in `desktop-wallpapers/` already ships this way: one folder per theme (`catppuccin`, `dracula`, `gruvbox`, `nord`, `tokyo-night`) with The Lord of the Rings, Game of Thrones, Narnia, Studio Ghibli and anime-scenery art picked to match each palette, all 1920x1080. The artwork belongs to its authors: [credits.md](credits.md) lists the artist and source of every picture. Each file name also ends with its source ID (`https://wallhaven.cc/w/<id>`; the two `narnia-wardrobe*` files are DeviantArt deviations).

Place your wallpapers in this directory to activate the slideshow. Press `$mod+F5` (or send `SIGUSR1` to the script) to skip to the next one without waiting for the interval.

---

## Color themes

The bundled themes are `dracula`, `gruvbox`, `catppuccin` (Mocha), `tokyo-night` and `nord`. Open the selector with `$mod+Shift+t`, or apply one directly:

```bash
theme-switcher.sh catppuccin
theme-switcher.sh tokyo-night
theme-switcher.sh nord
theme-switcher.sh gruvbox
theme-switcher.sh dracula
```

The selected theme is recorded in `~/.config/rice-theme/current` and applied consistently to i3, Rofi, Dunst, WezTerm, i3status-rs, Eww and i3lock. Theme definitions live under `themes/<name>/`; adding another directory with the same set of files makes it available to the selector:

| File            | Consumed by                                                     |
| --------------- | --------------------------------------------------------------- |
| `colors.sh`     | the lock screen, the GTK/icon/cursor themes, and any script that needs the raw palette |
| `i3.conf`       | spliced into `i3wm/config` between the `# >>> theme colors` markers |
| `i3status.toml` | spliced into the i3status-rs config (a full `[theme.overrides]` palette: transparent backgrounds, state as text colour) |
| `rofi.rasi`     | symlinked to `~/.config/rofi/current-theme.rasi`                 |
| `dunst.conf`    | concatenated into `~/.config/dunst/dunstrc` (colors + the icon theme) |
| `eww.scss`      | copied to `eww/_colors.scss`                                     |
| `wezterm.lua`   | symlinked and hot-reloaded by WezTerm                            |
| `picom.conf`    | focus-glow colour rule, spliced into `picom/picom.conf` between the `# >>> picom theme` markers |

**GTK apps.** Dracula and Nord name a GTK theme made for them (`Dracula`, `Nordic-darker`). The other three set `GTK_THEME="adw-gtk3-dark"`, and for those `theme-switcher.sh` writes the palette as libadwaita named colours to `~/.config/gtk-3.0/rice-colors.css` and `~/.config/gtk-4.0/rice-colors.css`, each imported by the `gtk.css` next to it (anything else in that `gtk.css` is left alone). libadwaita apps such as Nautilus and Settings pick the colours up on their own; GTK3 apps need the [adw-gtk3](https://github.com/lassekongo83/adw-gtk3) theme installed in `~/.themes` or `/usr/share/themes`. Apps read the stylesheet at startup, so one that is already open keeps its colours until it is reopened.

---

## Lock Screen (i3lock-color)

> **Important:** The lock screen uses [i3lock-color](https://github.com/Raymo111/i3lock-color), which is a fork of i3lock with support for visual customization. The default `i3lock` **does not** support the color, blur, clock, and indicator options used in this configuration.

The i3lock-color invocation lives in a single script (`~/.config/i3/scripts/lock-screen.sh`) shared by xss-lock (suspend / `loginctl lock-session`) and the `$mod+Escape` binding.

Configured features:

- colors inherited from the active desktop theme
- pre-rendered blurred background cache for instant locking, with live blur as fallback;
  the slideshow re-renders it after every wallpaper change, darkened by 30% so the clock
  reads on any picture (a theme that sets `LOCK_WALLPAPER` keeps its pinned image)
- the cache is built at the size of the whole X screen and each monitor's region is
  filled separately, so a 1920x1080 wallpaper is not stretched across a dual-head setup
- Clock (hours and minutes) over a short date, both sized to fit inside the ring
- Circular indicator (radius: 120px); the status texts are kept to twelve glyphs for the
  same reason
- JetBrainsMono Nerd Font
- Media and volume key passthrough

**Warning before the idle lock.** The X screen saver fires after 9m50s and xss-lock runs `dim-screen.sh`, which fades both monitors down (xrandr gamma, ease-out, to 25% of the current level) over the next 8 seconds; any key or mouse movement cancels it and restores the brightness at once. One 10s saver cycle later the locker starts — still 10 minutes in total. `xset s noblank` and `xset s noexpose` keep the X server from painting its own black saver window, which would hide the fade; the lock screen then stays on until DPMS powers the monitors down at 15 minutes.

Video playing in a Chromium-based browser suspends the X screen saver (by design), so neither the fade nor the idle lock happens while it plays.

**Games are exempt.** A controller sends no X input, so to X a player on a gamepad looks idle, and the screen used to dim and lock mid-game. When the saver fires while GameMode is active or a game window (`steam_app_*`, `gamescope`) sits on a workspace shown on a monitor, `dim-screen.sh` restarts X's idle clock instead of fading (`xset s reset`, which postpones DPMS too) and xss-lock never starts the locker. It is limited to games on purpose: a fullscreen terminal left behind must still lock. The flip side is that a game left open on screen keeps the session unlocked until it is closed or hidden. Add other game classes to `GAME_CLASSES` in the script (and to the i3/picom game rules).

---

## Notifications (Dunst)

`~/.config/dunst/dunstrc` is generated by `theme-switcher.sh` from three pieces, in this order:

1. `dunst/dunstrc.base` — layout and behaviour
2. `themes/<name>/dunst.conf` — colors (its first lines still belong to `[global]`)
3. `dunst/dunstrc.rules` — per-notification rules

The rules file must come last: a rule section in the base config would swallow the theme's `frame_color` into itself.

| Behaviour              | Setting                                                  |
| ---------------------- | -------------------------------------------------------- |
| Position               | top-right of the monitor under the pointer, below the bar |
| Stack                  | up to 6 cards, separated by an 8px gap                    |
| Blur                   | 12% see-through background (the alpha in each theme's `background`) so picom can frost them; text and frame stay opaque |
| Progress bar and icons | rounded (`progress_bar_corner_radius`, `icon_corner_radius`) |
| OSD                    | volume/brightness replace themselves and stay out of the history |
| Fullscreen             | notifications are delayed, except critical ones           |
| Context menu / URLs    | opened through Rofi with the active theme                 |

Do-not-disturb is on `$mod+Shift+,`, and the `notify` block in the bar shows and toggles the same state.

---

## Dynamic workspace labels

Empty workspaces keep the labels from the i3 config (`1 󰆍`, `2 󰖟`, ...); as soon as a workspace holds windows, `workspace-names.py` renames it after the apps on it — `3 󰙴 󰨞` for Claude and VS Code — and back again once it empties. Every binding uses `workspace number $wsN`, which matches only on the leading digits, so the keys keep working whatever the label says. The daemon is event-driven over i3 IPC (window new/close/move, no polling), reconnects across `i3 restart`, and re-reads the `set $wsN` labels on `$mod+Shift+c`. Extend the `ICONS` table in the script for apps it does not know yet; they show a generic window glyph until then.

Because labels change, `$mod+F9`/`$mod+F10` go through `workspace-resurrect.sh`, which saves and restores i3-resurrect layouts by workspace *number*.

---

## Game mode

`gamemode/gamemode.ini` (symlinked to `~/.config/gamemode.ini`) adds start/end hooks to [Feral GameMode](https://github.com/FeralInteractive/gamemode); its built-in defaults (CPU governor, priorities) stay as they are. While a game runs under `gamemoderun`, `gamemode-hook.sh`:

- switches Dunst to do-not-disturb (after a toast saying so)
- hides i3bar, so a floating game at the top of the screen no longer has the bar redrawing over it
- pauses the wallpaper slideshow, so feh never repaints the whole screen mid-game

When the last game exits, all three return to the state saved at start — a DND you had already switched on stays on. In Steam, set a game's launch options to `gamemoderun %command%`.

---

## Keybinding cheat sheet

`$mod+F1` opens a searchable list of every binding, generated from the live `~/.config/i3/config` — it cannot drift from the real config. The comment above a group of bindings is used as its description, `$mod` and the workspace variables are expanded, and pressing Enter runs the selected command through `i3-msg`.

---

## Gallery

### Rofi Launcher

![Rofi](./assets/img/rofi.png)

### Games

![Games](./assets/img/games.png)

### Workflow

![Work](./assets/img/i3wm-overview2.png)

### Lock Screen

![Lock Screen](./assets/img/lock-screen.png)

### SPF

![SPF](./assets/img/spf.png)

---

## Credits

The wallpapers are the work of their artists and of the rights holders of the films, series, books and games they show. [credits.md](credits.md) lists the artist and source of every picture.
