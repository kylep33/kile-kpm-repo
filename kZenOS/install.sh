#!/bin/sh
# Pulls the latest ZenOS release at install time, so this package never needs a rebuild per ZenOS version.
set -e
URL=https://github.com/xZenLabs/zen-os/releases/latest/download/zenos.koplugin.zip
PLUGINS=/mnt/us/koreader/plugins
# stage on /mnt/us, /tmp is a 32M tmpfs and zenos does not fit
ZIP=$PLUGINS/.zenos.koplugin.zip
STAGE=$PLUGINS/.zenos-stage
[ -d "$PLUGINS" ] || { echo "KOReader not found at /mnt/us/koreader, install it first"; exit 1; }
rm -rf "$ZIP" "$STAGE"
# stock kindle CA certs are too old for github, koreader ships a current bundle
CA=/mnt/us/koreader/data/ca-bundle.crt
CURL_CA=""
[ -f "$CA" ] && CURL_CA="--cacert $CA"
curl $CURL_CA -fsSL -o "$ZIP" "$URL" || { echo "could not download ZenOS from $URL, check wifi and try again"; exit 1; }
mkdir -p "$STAGE"
unzip -q "$ZIP" -d "$STAGE" || { echo "downloaded ZenOS zip is broken, try again"; rm -rf "$ZIP" "$STAGE"; exit 1; }
[ -f "$STAGE/zenos.koplugin/main.lua" ] || { echo "ZenOS zip has no zenos.koplugin folder, release layout changed"; rm -rf "$ZIP" "$STAGE"; exit 1; }
rm -rf "$PLUGINS/zenos.koplugin"
mv "$STAGE/zenos.koplugin" "$PLUGINS/"
rm -rf "$ZIP" "$STAGE"
echo "ZenOS $(sed -n 's/.*version = "\(.*\)".*/\1/p' "$PLUGINS/zenos.koplugin/_meta.lua") installed. Restart KOReader to load it."
