# MacOS-Style-Gnome

A Mac-style **layout** for GNOME, for people who are comfortable with how a Mac is laid out: menus in a top bar, a dock at the bottom, and search on `Super` + `Space`.

![Desktop with a menu bar at the top and a dock at the bottom](screenshots/desktop.jpg)

> **This doesn't use macOS icons, and that's on purpose.** It borrows the layout, not Apple's artwork. The icons are [Adwair](https://github.com/kusaida/Adwair), which keeps GNOME's own style. It isn't connected to or endorsed by Apple.

Made on Arch with GNOME 51. Other versions may work but haven't been tried.

## Screenshots

| System menu | Quick Settings | Calendar |
| --- | --- | --- |
| ![System menu](screenshots/system-menu.jpg) | ![Quick Settings](screenshots/quick-settings.jpg) | ![Calendar with weather](screenshots/calendar.jpg) |

**Overview**

![Overview with workspaces along the top](screenshots/overview.jpg)

**App menu in the dock**

![App menu opened from the dock](screenshots/start-menu.jpg)

**Files and Settings.** The sidebar icons follow your accent colour.

![Files and Settings with blue sidebar icons](screenshots/files-settings.jpg)

## Install

**Already using my Twilight-Yaru look?** Follow [Switching looks](#switching-looks) first.

This is my own desktop, so it's opinionated. It changes shortcuts and turns on automatic tiling. Read the lists below first.

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/MacOS-Style-Gnome/main/install.sh | bash
```

Then log out and back in. This isn't optional, because Global Menu only loads when you log in:

```bash
gnome-session-quit --logout
```

To see the weather in the calendar, add your city in the GNOME Weather app. If you don't have GNOME Weather, install it first.

To leave general GNOME settings alone (accent colour, window buttons, shortcuts and so on), use this instead:

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/MacOS-Style-Gnome/main/install.sh | bash -s -- --no-desktop
```

It downloads the extensions from [extensions.gnome.org](https://extensions.gnome.org), matched to your GNOME version, and skips any you already have. It also saves your current values for every setting it changes, so you can undo it later.

### Icons

Adwair isn't downloaded for you. Install it first and the setup selects it:

```bash
git clone --depth 1 https://github.com/kusaida/Adwair.git
cd Adwair && ./install.sh
```

## What it sets up

### Extensions

| Extension | What it does here |
| --- | --- |
| Simple Desktop (Simple Taskbar) | The dock, the app menu and `Super` + `Space` search (required) |
| Global Menu for GNOME | The menus and system menu in the top bar (required) |
| Blur my Shell | Blur on the top bar, dock and popups (required) |
| Sanket | Narrow calendar with weather, and notifications in Quick Settings |
| Gnome 4x, 5x UI Improvements | Bigger workspace previews in the overview |
| User Themes | Loads shell themes. This look uses GNOME's own, so it's here if you want to add one |
| Mosaic | Automatic tiling |
| Rounded Window Corners Native | Rounded corners on every window |
| Workspace Indicator | Workspace previews in the top bar |
| AppIndicator and KStatusNotifierItem Support | Tray icons |

### Settings

| Where | What |
| --- | --- |
| Simple Desktop | GNOME's top bar plus a dock at the bottom, 48 px icons, app grid icon opens the app menu, clock on the right, my pinned apps. Starts on the desktop. No power button in the app menu, as the system menu has those. Scrolling over the top bar or dock no longer switches workspaces, as the workspace previews do that |
| Global Menu | App grid icon instead of a logo. Lock, restart and shut down are in the system menu, so they're hidden from Quick Settings, along with Settings, Screenshot, the battery and background apps |
| Blur my Shell | The same blur on the top bar, dock and popups. No blur behind apps |
| Sanket | One narrow column: the date, the calendar, then the weather. Calendar events are hidden, and notifications are in Quick Settings |
| UI Improvements | Workspace previews always show in the overview, at double GNOME's usual size. The search box stays hidden until you start typing. These are its defaults |
| Mosaic | Tiles windows automatically, 2 px gaps, 4 px border, no panel icon, resize shortcuts off |
| Files and Settings | Accent-coloured sidebar icons, slightly stronger hover, slightly see-through Files sidebar |
| GNOME | Dark style, blue accent, minimise and maximise buttons, no hot corner, no edge tiling (Mosaic does that) |

If you have a laptop, turn **Hide battery** off in Global Menu's settings to see your battery level.

The Files and Settings changes go in a marked block in `~/.config/gtk-4.0/gtk.css`. Anything else in that file is left alone.

### Logging out

The system menu has Sleep, Restart, Shut Down and Lock Screen, but no Log Out. To log out, run this:

```bash
gnome-session-quit --logout
```

If you'd rather have it in the menu, turn on **Log Out** in Global Menu's settings.

### Shortcuts

| Keys | Does |
| --- | --- |
| `Super` | Overview and search |
| `Super` + `Space` | Quick search |
| `Alt` + arrows | Move focus between windows |
| `Alt` + `Q` | Close window |
| `Alt` + `H` | Minimise window |
| `Super` + `Shift` + `S` | Screenshot |
| `Super` + `Shift` + `O` | Change tile direction |

- `Alt` + `Left` and `Alt` + `Right` normally mean Back and Forward in browsers and Files. With this setup they move between windows instead.
- `Super` + `Space` normally switches keyboard layouts. If you use more than one, pick another shortcut for that in Settings.

## Ubuntu + GNOME 50

Ubuntu adds its own dock and tiling, and both get in the way here. I suggest turning them off:

**Ubuntu Dock.** Otherwise you'll have two docks.

```bash
gnome-extensions disable ubuntu-dock@ubuntu.com
```

**Enhanced Tiling.** It does the same job as Mosaic, and the two can clash.

```bash
gnome-extensions disable tiling-assistant@ubuntu.com
```

**Rounded corners on GNOME 50** (Ubuntu 26.04). This installs Rounded Window Corners Native. If it doesn't work properly on GNOME 50, use [Rounded Window Corners Reborn](https://extensions.gnome.org/extension/7048/rounded-window-corners-reborn/) instead. Turn Native off first, so you aren't running both:

```bash
gnome-extensions disable rounded-window-corners@ztrahmet.github.io
```

Then install Reborn from Extension Manager.

To get any of these back, run the same command with `enable`. The installer reminds you about the dock and Enhanced Tiling, but doesn't turn them off for you. I haven't tested this on Ubuntu.

## Update

Run the install command again.

**Installed this before 31 December 2026?** Just Perfection and Caffeine aren't part of it any more. Updating turns Just Perfection off, because it clashes with what replaced it, and leaves Caffeine alone. To delete any you don't want:

```bash
gnome-extensions uninstall just-perfection-desktop@just-perfection
gnome-extensions uninstall caffeine@patapon.info
```

Then log out and back in.

## Switching looks

I have two setups: [Twilight-Yaru](https://github.com/Soloredis/Gnome-Twilight-Yaru-Theme) (light blurred taskbar, dark text) and [MacOS-Style-Gnome](https://github.com/Soloredis/MacOS-Style-Gnome) (top bar and dock).

**Log out in between.** Going straight from one to the other can break tiling and leave extensions stuck off until you log out.

To go from MacOS-Style-Gnome to Twilight-Yaru:

**1. Remove this look and its extensions:**

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/MacOS-Style-Gnome/main/uninstall.sh | bash -s -- --remove-extensions
```

This deletes every extension on the list above, **including any you already had before**. Extensions that came with your system are left alone.

**2. Log out and back in.**

**3. Install the other look:**

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/Gnome-Twilight-Yaru-Theme/main/full.sh | bash
```

**4. Log out and back in again.**

Going the other way? Follow the [same steps in the Twilight-Yaru README](https://github.com/Soloredis/Gnome-Twilight-Yaru-Theme#switching-looks).

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/MacOS-Style-Gnome/main/uninstall.sh | bash
```

This puts back your old settings. The extensions stay on your computer, but any this turned on are turned off again.

**To delete the extensions as well:**

```bash
curl -fsSL https://raw.githubusercontent.com/Soloredis/MacOS-Style-Gnome/main/uninstall.sh | bash -s -- --remove-extensions
```

This deletes every extension on the list above, **including any you already had before**. Extensions that came with your system are left alone.

Log out and back in either way.

## Older versions

My earlier guide, built on Arc Menu, Dash to Dock, Kiwi and V-Shell, is in [docs/older-setup.md](docs/older-setup.md).
