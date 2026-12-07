# QIDI Studio Flatpak (unofficial)

A Flatpak of [QIDI Studio](https://github.com/QIDITECH/QIDIStudio), the slicer for QIDI 3D
printers. It repackages QIDI's official **Ubuntu 24 AppImage** (currently **v2.07.02.73**) on
the GNOME 51 runtime, so it runs the same on any distro: Arch/CachyOS, Fedora, Bazzite and
other Fedora Atomic images, Ubuntu, and so on. Intel, AMD and NVIDIA GPUs all work.

This is not an official QIDI build and QIDI does not support it. App bugs go to
[QIDITECH/QIDIStudio](https://github.com/QIDITECH/QIDIStudio/issues); packaging bugs go here.

## Install

Download `QIDIStudio.flatpak` from the
[Releases page](https://github.com/pekulior-sudo/qidi-studio-flatpak/releases).
The bundle pulls the GNOME runtime (about 400 MB, one time) from Flathub.

### CachyOS / Arch

```sh
sudo pacman -S --needed flatpak
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user ./QIDIStudio.flatpak
```

Log out and back in once after first installing Flatpak so the app shows up in your menu.

### Bazzite (and other Fedora Atomic: Silverblue, Kinoite, Aurora, Bluefin)

Flatpak and Flathub come preinstalled. Nothing needs layering and no reboot is required.

```sh
flatpak install --user ./QIDIStudio.flatpak
```

If it says the `flathub` remote is missing for `--user`, either add it with the
`remote-add --user` line from the CachyOS section, or install system-wide instead with
`flatpak install ./QIDIStudio.flatpak`. You can also open the file in Discover (KDE) or
Software (GNOME).

**NVIDIA images (bazzite-nvidia, etc.):** nothing extra is needed. Flatpak installs the
`org.freedesktop.Platform.GL.nvidia-*` extension that matches your driver. After a driver
update, run `flatpak update` so the extension version keeps matching. If it doesn't match,
the 3D view falls back to software rendering or the app won't start.

### Run

From the app menu (**QIDI Studio**) or:

```sh
flatpak run io.github.pekulior_sudo.QIDIStudio
flatpak run io.github.pekulior_sudo.QIDIStudio ~/Downloads/model.stl   # open a file
```

On hybrid-graphics laptops it uses the default (integrated) GPU. To use the NVIDIA dGPU,
pick "Run using dedicated graphics card" from the launcher's right-click menu if your desktop
offers it, or run:

```sh
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia flatpak run io.github.pekulior_sudo.QIDIStudio
```

### Update / uninstall

Bundles don't auto-update. To update, install the newer `.flatpak` the same way.

```sh
flatpak uninstall io.github.pekulior_sudo.QIDIStudio
```

Uninstalling leaves your settings in `~/.config/QIDIStudio`.

## Settings

The app uses the normal `~/.config/QIDIStudio`, the same folder the AppImage uses. Your
printers, filament and process presets, and login carry over in both directions. Don't run
the AppImage and the Flatpak at the same time.

To keep the Flatpak's settings separate instead, delete the `export XDG_CONFIG_HOME=...`
line in `qidi-studio.sh` and rebuild. Settings then live in
`~/.var/app/io.github.pekulior_sudo.QIDIStudio/config/QIDIStudio`.

## Permissions

| Permission | Why |
|---|---|
| `--share=network` | Printer discovery (SSDP), LAN control/upload, cloud, online models |
| `--socket=x11`, `GDK_BACKEND=x11` | The 3D view (wxGTK + OpenGL) needs X11; under Wayland it runs via XWayland |
| `--device=dri` | GPU acceleration (Mesa or NVIDIA, picked automatically) |
| `--filesystem=home` | Open and save STL/3MF/STEP/G-code anywhere in your home folder; the app's file dialogs don't use portals |
| `--filesystem=xdg-config/QIDIStudio:create` | Shared settings (see above) |
| `WEBKIT_DISABLE_COMPOSITING_MODE`, `WEBKIT_DISABLE_DMABUF_RENDERER` | Prevent a blank Home tab or Device page in the embedded web views on some GPU/driver combinations |

To use files outside `$HOME` (for example a NAS mount under `/mnt`):
`flatpak override --user --filesystem=/mnt/nas io.github.pekulior_sudo.QIDIStudio`.

## Known issues

- **Printers on another VLAN/subnet aren't auto-discovered.** Discovery uses multicast
  (SSDP/mDNS), and multicast doesn't cross subnets. The AppImage has the same limitation.
  Add the printer by IP address instead; after that it connects normally. Alternatively,
  enable an mDNS/SSDP reflector on your router.
- **Theming on KDE:** GTK dialogs use Adwaita, so some list headers may look plain.
  Installing `org.gtk.Gtk3theme.Breeze` from Flathub makes them match Plasma.
- **"Single instance" preference (off by default) is untested in the sandbox.** With it
  off, opening a file while the app is running starts a second window, the same as the
  AppImage does.
- Harmless console noise: `Gtk-CRITICAL gtk_window_resize`, missing
  `colorreload-gtk-module`, and `Could not resolve host: api.qiditech.com` (an upstream
  hostname that doesn't exist).

## Build it yourself

Uses the Flathub-packaged builder, so the same steps work on immutable distros like
Bazzite:

```sh
flatpak install --user flathub org.flatpak.Builder
git clone https://github.com/pekulior-sudo/qidi-studio-flatpak && cd qidi-studio-flatpak

# build + install
flatpak run org.flatpak.Builder --user --install --force-clean \
  --install-deps-from=flathub build-dir io.github.pekulior_sudo.QIDIStudio.yml

# single-file bundle
flatpak run org.flatpak.Builder --repo=repo --force-clean build-dir io.github.pekulior_sudo.QIDIStudio.yml
flatpak build-bundle repo QIDIStudio.flatpak io.github.pekulior_sudo.QIDIStudio \
  --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo

# lint
flatpak run --command=flatpak-builder-lint org.flatpak.Builder \
  --exceptions --user-exceptions lint-exceptions.json manifest io.github.pekulior_sudo.QIDIStudio.yml
```

GitHub Actions builds the bundle on every push. Pushing a `v*` tag attaches it to a GitHub
release.

### Updating to a new QIDI release

Change the AppImage `url` and `sha256` in the manifest (or run
`flatpak-external-data-checker --update io.github.pekulior_sudo.QIDIStudio.yml`), then add a
`<release>` entry to the metainfo. If the new AppImage links a newer FFmpeg, update the
library names in the build step. Check with
`readelf -d squashfs-root/bin/qidi-studio | grep NEEDED`.

### How it's put together

- The AppImage is extracted at build time; `bin/qidi-studio` and `resources/` go to `/app/qidi`.
- The AppImage bundles only FFmpeg 7 (`libavcodec.so.61` and friends). The runtime ships
  FFmpeg 8 (`.so.62`), so those four libraries go into `/app/lib`. GTK3, WebKitGTK 4.1,
  libsoup3, GStreamer and GL all come from the GNOME runtime.
- `qidi-studio.sh` replaces the AppImage's `AppRun` launcher.

## License

The [MIT license](LICENSE) in this repo covers **only the packaging files**: the manifest,
launcher script, desktop file, metainfo, workflow and this README.

QIDI Studio itself is not covered by it. It is QIDI Technology's software under its own
license (AGPL-3.0), and its source code is at
[github.com/QIDITECH/QIDIStudio](https://github.com/QIDITECH/QIDIStudio).
