# Quick Settings Tweaks (GNOME 48–51 Fork)

> **Fork Notice:** This repository is a fork of the original [qwreey/quick-settings-tweaks](https://github.com/qwreey/quick-settings-tweaks.git) project, updated to restore compatibility with **GNOME Shell 49, 50, and 51** (verified on **Arch Linux with GNOME 51**). All original credit goes to [qwreey](https://github.com/qwreey) and the upstream contributors.

<div align="center">

### Let's tweak GNOME Quick Settings!

Quick Settings Tweaks lets you add Media Controls, Notifications, and Volume Mixer widgets to the GNOME Quick Settings panel, customize the layout, and hide unused toggles.

</div>

## What's Fixed in This Fork

- **GNOME Shell 50 & 51 metadata support** (`shell-version`: `["48", "49", "50", "51"]`).
- **Removed `Shell.GLSLEffect` (GNOME 51):** `RoundClipEffect` now uses `Clutter.ShaderEffect` with `vfunc_get_static_snippet()` and name-based uniforms on GNOME 51+, while keeping `Shell.GLSLEffect` on GNOME 48–50. Also fixes an out-of-bounds index bug (`bounds[4]`) in `max_radius`.
- **Notifications DND toggle (GNOME 49–51):** Replaced the removed/changed `DoNotDisturbSwitch` with a GSettings-backed `St.Button` synced to `org.gnome.desktop.notifications` (`show-banners`) with proper signal cleanup. Updated `St.ButtonMask.ONE` to `St.ButtonMask.PRIMARY`.
- **Overlay menu positioning (GNOME 49–50):** Added horizontal `BindConstraint` (`xconstraint`) with center alignment and clamped negative `offsetY`.
- **Other GNOME 51 API updates:**
  - `VolumeMixer`: uses `slider.menu.open({ animate: true })` on GNOME 51+ and `slider.menu.open(true)` on GNOME 48–50.
  - `gesture.ts`: replaced `event.get_device()` with `event.get_source_device()`.
  - `media.ts`: ensured `DBusProxy` is instantiated with `new` for GNOME 51's `Gio.DBusProxy.makeProxyWrapper()` class return.
  - Updated `@girs/gjs` (`^5.6.0`) and `@girs/gnome-shell` (`^51.0.1`).

---

## Installation

### Option 1: Automated Script (Recommended)

Use [setup.sh](setup.sh) to handle everything automatically.

#### From source
```bash
chmod +x setup.sh
./setup.sh
```

Required packages (if not already installed):
- **Arch Linux:** `sudo pacman -S nodejs npm gnome-shell glib2 gettext unzip`
- **Fedora:** `sudo dnf install nodejs npm gnome-shell glib2 gettext unzip`
- **Ubuntu/Debian:** `sudo apt install nodejs npm gnome-shell libglib2.0-bin gettext unzip`

#### From a pre-built zip (no Node.js required)
```bash
chmod +x setup.sh
./setup.sh --zip path/to/quick-settings-tweaks@qwreey.shell-extension.zip
```

#### Uninstall
```bash
./setup.sh --uninstall
```

After installing, **log out and log back in** to your GNOME session.

---

### Option 2: Manual Installation (from zip)

1. Extract the zip so that `metadata.json` and `extension.js` sit **directly** inside:
   ```text
   ~/.local/share/gnome-shell/extensions/quick-settings-tweaks@qwreey/
   ```
   > **Important:** The folder name must be exactly `quick-settings-tweaks@qwreey` (not `quick-settings-tweaks@qwreey.shell-extension`).

2. Compile the GSettings schema:
   ```bash
   glib-compile-schemas ~/.local/share/gnome-shell/extensions/quick-settings-tweaks@qwreey/schemas
   ```

3. Enable the extension, then log out and log back in:
   ```bash
   gnome-extensions enable quick-settings-tweaks@qwreey
   ```

---

### Option 3: Build Manually

```bash
npm install
./install.sh build
./install.sh install-enable
```

---

## Troubleshooting

If the extension fails to load or shows an error, check GNOME Shell logs:

```bash
journalctl /usr/bin/gnome-shell -n 50 --no-pager | grep -i -E "qstweaks|quick-settings-tweaks|error"
```

Common issues:
- **`Error opening directory .../schemas`:** Check that the extension folder is named `quick-settings-tweaks@qwreey`.
- **`Permission denied` during build:** Ensure your current user owns the repository directory (`sudo chown -R "$USER:$USER" .`).
- **Missing schema error:** Run `glib-compile-schemas ~/.local/share/gnome-shell/extensions/quick-settings-tweaks@qwreey/schemas`.

---

## Features

| With this extension, you can... | How it appears |
|:-------------------------------|:--------------:|
| **Add the Media Controls Widget**<br>Control music and videos directly from Quick Settings with cover-art gradient colors. | <img src=".github/images/media-control.png" width="600px" alt="Media controls widget screenshot"> |
| **Add the Volume Mixer Widget**<br>Adjust per-application volumes directly from the Quick Settings sound menu. | <img src=".github/images/volume-mixer.png" width="600px" alt="Volume mixer widget screenshot"> |
| **Add the Notifications Widget**<br>View and manage notifications inside Quick Settings. | <img src=".github/images/notifications.png" width="600px" alt="Notifications widget screenshot"> |
| **Customize Layout**<br>Hide, reorder, and style panel indicators and Quick Settings toggles. | <img src=".github/images/layout.png" width="600px" alt="Layout screenshot"> |
| **Overlay Menu Layout**<br>Display sub-menus as overlays with customizable width, anchor, and animation. | <img src=".github/images/overlay.png" width="600px" alt="Overlay menu screenshot"> |

## Credits

- Upstream project: [https://github.com/qwreey/quick-settings-tweaks.git](https://github.com/qwreey/quick-settings-tweaks.git)
- Original author: [qwreey](https://github.com/qwreey)
- License: LGPL-3.0-or-later
