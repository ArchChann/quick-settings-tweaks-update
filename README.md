# Quick Settings Tweaks (GNOME 48–51 Fork)

Fork of [qwreey/quick-settings-tweaks](https://github.com/qwreey/quick-settings-tweaks) updated for **GNOME Shell 48–51**.

## What's Fixed

- `shell-version`: `["48", "49", "50", "51"]`.
- `RoundClipEffect`: uses `Clutter.ShaderEffect` on GNOME 51+ (keeps `Shell.GLSLEffect` on 48–50) and fixes `bounds[4]` bug.
- Notifications DND toggle: GSettings-backed `St.Button` synced to `org.gnome.desktop.notifications` (`show-banners`), `St.ButtonMask.PRIMARY`.
- Overlay menu positioning: horizontal `BindConstraint` centered and clamped negative `offsetY`.
- GNOME 51 API updates (`VolumeMixer` `menu.open({ animate: true })`, `event.get_source_device()`, `@girs/gjs` `^5.6.0`, `@girs/gnome-shell` `^51.0.1`).

## Install

**From Release zip** (no clone needed):
Download the zip from [Releases](https://github.com/ArchChann/quick-settings-tweaks-update/releases), then run:
```bash
gnome-extensions install --force quick-settings-tweaks@qwreey.shell-extension.zip
gnome-extensions enable quick-settings-tweaks@qwreey
```

**Compile from source** (needs `node`, `npm`, `zip`):
```bash
./build.sh
gnome-extensions install --force target/quick-settings-tweaks@qwreey.shell-extension.zip
gnome-extensions enable quick-settings-tweaks@qwreey
```

**Uninstall:**
```bash
gnome-extensions uninstall quick-settings-tweaks@qwreey
```

Log out and log back in after installing.

## Features

| Feature | Preview |
|:--------|:-------:|
| **Media Controls** | <img src=".github/images/media-control.png" width="600px" alt="Media controls widget screenshot"> |
| **Volume Mixer** | <img src=".github/images/volume-mixer.png" width="600px" alt="Volume mixer widget screenshot"> |
| **Notifications** | <img src=".github/images/notifications.png" width="600px" alt="Notifications widget screenshot"> |
| **Customize Layout** | <img src=".github/images/layout.png" width="600px" alt="Layout screenshot"> |
| **Overlay Menu** | <img src=".github/images/overlay.png" width="600px" alt="Overlay menu screenshot"> |

## Credits

- Upstream: [qwreey/quick-settings-tweaks](https://github.com/qwreey/quick-settings-tweaks)
- License: LGPL-3.0-or-later
