#!/bin/sh
# Assemble the GitHub Pages site for the Flatpak repo.
#
#   ci/make-site.sh REPO_DIR PUBKEY_FILE OUT_DIR BASE_URL
#
# REPO_DIR     OSTree repo produced by flatpak-builder + flatpak build-update-repo
# PUBKEY_FILE  binary (non-armored) GPG public key that signed the repo
# OUT_DIR      site directory to create (uploaded as the Pages artifact)
# BASE_URL     public URL of the site, no trailing slash
#
# Fails if the site is over 900 MB or any file is 100 MB or more.
set -eu

repo=$1 pubkey=$2 out=$3 base=$4
app_id=io.github.pekulior_sudo.QIDIStudio
here=$(dirname "$0")

rm -rf "$out"
mkdir -p "$out"
# The repo minus local-only state (lock file, tmp/, staging dirs).
cp -a "$repo" "$out/repo"
rm -rf "$out/repo/tmp" "$out/repo/.lock" "$out/repo/state"

key=$(base64 -w0 "$pubkey")

cat > "$out/qidi.flatpakrepo" <<EOF
[Flatpak Repo]
Title=QIDI Studio (unofficial Flatpak)
Url=$base/repo/
Homepage=https://github.com/pekulior-sudo/qidi-studio-flatpak
Comment=Unofficial Flatpak of QIDI Studio, the slicer for QIDI 3D printers
GPGKey=$key
EOF

cat > "$out/QIDIStudio.flatpakref" <<EOF
[Flatpak Ref]
Title=QIDI Studio (unofficial Flatpak)
Name=$app_id
Branch=stable
Url=$base/repo/
SuggestRemoteName=qidi
Homepage=https://github.com/pekulior-sudo/qidi-studio-flatpak
IsRuntime=false
RuntimeRepo=https://dl.flathub.org/repo/flathub.flatpakrepo
GPGKey=$key
EOF

sed "s|@BASE_URL@|$base|g" "$here/index.html" > "$out/index.html"

# GitHub Pages: published site must stay under 1 GB; keep every file under 100 MB.
total=$(du -sb "$out" | cut -f1)
big=$(find "$out" -type f -size +99M)
echo "Site size: $((total / 1000000)) MB in $(find "$out" -type f | wc -l) files"
echo "Largest files:"
find "$out" -type f -printf '%s %P\n' | sort -rn | head -5 | awk '{printf "  %6.1f MB  %s\n", $1/1e6, $2}'
if [ -n "$big" ]; then
    echo "ERROR: files of 100 MB or more:" >&2
    echo "$big" >&2
    exit 1
fi
if [ "$total" -gt 900000000 ]; then
    echo "ERROR: site is over 900 MB" >&2
    exit 1
fi
