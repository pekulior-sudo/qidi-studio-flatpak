# QIDI Studio Flatpak (unofficial)

A Flatpak of [QIDI Studio](https://github.com/QIDITECH/QIDIStudio), the slicer for QIDI 3D
printers. It repackages QIDI's official **Ubuntu 24 AppImage** (currently **v2.07.02.73**) on
the GNOME 51 runtime, so it runs the same on any distro: Arch/CachyOS, Fedora, Bazzite and
other Fedora Atomic images, Ubuntu, and so on. Intel, AMD and NVIDIA GPUs all work.

This is not an official QIDI build and QIDI does not support it. App bugs go to
[QIDITECH/QIDIStudio](https://github.com/QIDITECH/QIDIStudio/issues); packaging bugs go here.

## Install

The app is published in a signed Flatpak repository on GitHub Pages
(<https://pekulior-sudo.github.io/qidi-studio-flatpak/>). Installing from it gets you updates
with `flatpak update`, GNOME Software or KDE Discover. The GNOME runtime (about 400 MB, one
time) comes from Flathub.

### CachyOS / Arch

```sh
sudo pacman -S --needed flatpak
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remote-add --user --if-not-exists qidi https://pekulior-sudo.github.io/qidi-studio-flatpak/qidi.flatpakrepo
flatpak install --user qidi io.github.pekulior_sudo.QIDIStudio
```

Log out and back in once after first installing Flatpak so the app shows up in your menu.

### Bazzite (and other Fedora Atomic: Silverblue, Kinoite, Aurora, Bluefin)

Flatpak and Flathub come preinstalled. Nothing needs layering and no reboot is required.

```sh
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remote-add --user --if-not-exists qidi https://pekulior-sudo.github.io/qidi-studio-flatpak/qidi.flatpakrepo
flatpak install --user qidi io.github.pekulior_sudo.QIDIStudio
```

The first line only matters if Flathub is set up system-wide but not for your user; it
does nothing if the remote already exists.

### Other ways to install

- **One click:** open
  [QIDIStudio.flatpakref](https://pekulior-sudo.github.io/qidi-studio-flatpak/QIDIStudio.flatpakref)
  with GNOME Software or KDE Discover.
- **Offline bundle:** download `QIDIStudio.flatpak` from the
  [Releases page](https://github.com/pekulior-sudo/qidi-studio-flatpak/releases) and run
  `flatpak install --user ./QIDIStudio.flatpak`. Bundles from `v2.07.02.73-2` on also add
  the repository, so they get updates too.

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

```sh
flatpak update                                    # updates everything, including QIDI Studio
flatpak uninstall io.github.pekulior_sudo.QIDIStudio
flatpak remote-delete --user qidi                 # optional: remove the repository
```

The `v2.07.02.73-1` bundle doesn't point at the repository, so it can't update itself.
Replace it once by installing from the repository as above.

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

GitHub Actions builds an unsigned bundle on every push. Pushing a `v*` tag (or starting the workflow on one) also:

- signs the OSTree commit and summary with the key in the `GPG_PRIVATE_KEY` repo secret
  (ASCII-armored, no passphrase),
- deploys the repository, `qidi.flatpakrepo`, `QIDIStudio.flatpakref` and an index page to
  GitHub Pages (`ci/make-site.sh`; the build fails if the site exceeds 900 MB or any file
  reaches 100 MB),
- attaches a bundle that points at that repository to a GitHub release.

Each release publishes a fresh repository containing only the newest build (about 160 MB),
so the site doesn't grow over time. Installed copies update normally.

Setup needed once in the GitHub repo: Pages source set to "GitHub Actions", and the
`github-pages` environment allowing deployments from `v*` tags.

### Updating to a new QIDI release

This happens automatically. `.github/workflows/update.yml` runs daily at 03:23 UTC and can
also be started by hand from the Actions tab. When QIDI publishes a new release, it:

1. updates the AppImage `url` and `sha256` in the manifest and adds a `<release>` to the
   metainfo, using `flatpak-external-data-checker` and the manifest's `x-checker-data`;
2. lints, builds and installs the result, and fails if `/app/qidi/bin/qidi-studio` (or
   the bundled FFmpeg libraries) has any library that can't be found inside the sandbox;
3. pushes the change to main, tags `v<version>-1` and runs the release build for that tag.

It fails, and publishes nothing, if the AppImage name pattern doesn't match exactly one
asset of the new release. On any failure it opens an issue labeled `auto-update`, or
comments on the open one. The daily check skips a version that already has a tag or an
open issue. Close the issue, or run the workflow by hand, to retry. Runs started from a
branch other than main, or with "dry run" ticked, build and test but never publish.

A common cause of failure is a new AppImage that links a newer FFmpeg. In that case,
update the library names in the build step. Check them with
`readelf -d squashfs-root/bin/qidi-studio | grep NEEDED`.

To update by hand instead, change the AppImage `url` and `sha256` in the manifest, add a
`<release>` entry to the metainfo, push, and tag `v<version>-1`.

### Rolling back a bad release

If a release is broken, republish the previous one as a new revision. In
**Actions → Republish an earlier release → Run workflow**, enter the last good tag (e.g.
`v2.07.02.73-2`), or from a terminal:

```sh
gh workflow run rollback.yml -f tag=v2.07.02.73-2
```

This restores that tag's manifest, metainfo, desktop file and launcher onto main, and tags
the result as the next free revision (`v2.07.02.73-3`). It then runs the release build
for that tag. Installed copies move back to the older build on their next `flatpak update`.
The daily check won't re-release the bad version, because its tag still exists. It picks
up the next QIDI release as usual. Tick "dry run" to see the diff without publishing.

To pause the daily check, for example while waiting for a fix from QIDI:

```sh
gh workflow disable update.yml    # pause
gh workflow enable update.yml     # resume
```

You can also use the "…" menu on the workflow's page in the Actions tab. GitHub also pauses
scheduled workflows by itself after 60 days without activity in the repo; re-enable it the
same way.

### How it's put together

- The AppImage is extracted at build time; `bin/qidi-studio` and `resources/` go to `/app/qidi`.
- The AppImage bundles only FFmpeg 7 (`libavcodec.so.61` and friends). The runtime ships
  FFmpeg 8 (`.so.62`), so those four libraries go into `/app/lib`. GTK3, WebKitGTK 4.1,
  libsoup3, GStreamer and GL all come from the GNOME runtime.
- `qidi-studio.sh` replaces the AppImage's `AppRun` launcher.

## License

The [MIT license](LICENSE) in this repo covers **only the packaging files**: the manifest,
launcher script, desktop file, metainfo, workflows, CI scripts and this README.

QIDI Studio itself is not covered by it. It is QIDI Technology's software under its own
license (AGPL-3.0), and its source code is at
[github.com/QIDITECH/QIDIStudio](https://github.com/QIDITECH/QIDIStudio).
