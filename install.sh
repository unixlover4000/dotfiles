#!/usr/bin/env bash
# Arch Linux setup. Needs yay. Existing configs are moved aside, not deleted.
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"

grep -vE '^\s*(#|$)' "$repo/packages.txt" | xargs -o yay -S --needed

# screentime (autostarted by hyprland.lua) is built from its own repo
build="$(mktemp -d)"
git clone --depth 1 https://github.com/unixlover4000/screentime "$build"
(cd "$build" && makepkg -Cfsi)

stamp="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$HOME/.config"
for src in "$repo"/.config/*; do
    dest="$HOME/.config/$(basename "$src")"
    if [ -e "$dest" ] || [ -L "$dest" ]; then mv "$dest" "$dest.bak-$stamp"; fi
    cp -r "$src" "$dest"
done

wall="$HOME/Pictures/wallpapers/wallhaven-jel1jq.jpg"
if [ ! -f "$wall" ]; then
    mkdir -p "$(dirname "$wall")"
    curl -fL -o "$wall" https://w.wallhaven.cc/full/je/wallhaven-jel1jq.jpg
fi

sudo systemctl enable --now NetworkManager bluetooth
echo "Done. Log into Hyprland, then open nvim once to install plugins."
