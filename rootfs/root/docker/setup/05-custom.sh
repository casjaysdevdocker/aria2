#!/usr/bin/env bash
# casjaysdevdocker/aria2 - install the pinned AriaNg web client.
set -euo pipefail

ARIANG_VERSION="1.3.15"
ARIANG_SHA256="d2317e441966ad31f1e342cb6a6cc1c51808fb0a10cf6e39cb30b0517b3e7823"
ARIANG_URL="https://github.com/mayswind/AriaNg/releases/download/${ARIANG_VERSION}/AriaNg-${ARIANG_VERSION}.zip"
ARIANG_HOME="/usr/local/share/ariang"
DOWNLOAD_DIR="$(mktemp -d /tmp/ariang-XXXXXX)"
trap 'rm -r -- "$DOWNLOAD_DIR"' EXIT

for service_dir in aria2 nginx; do
  source_dir="/tmp/etc/$service_dir"
  target_dir="/etc/$service_dir"
  if [ -d "$source_dir" ]; then
    mkdir -p "$target_dir"
    cp -R "$source_dir/." "$target_dir/"
  fi
done

ARCHIVE="${DOWNLOAD_DIR}/AriaNg-${ARIANG_VERSION}.zip"
LOCAL_ARCHIVE="/tmp/ariang-src/AriaNg-${ARIANG_VERSION}.zip"
if [ -f "$LOCAL_ARCHIVE" ]; then
  cp "$LOCAL_ARCHIVE" "$ARCHIVE"
else
  curl --fail --location --silent --show-error --connect-timeout 10 --max-time 180 \
    --output "$ARCHIVE" "$ARIANG_URL"
fi
printf '%s  %s\n' "$ARIANG_SHA256" "$ARCHIVE" | sha256sum -c -
if [ -f "$LOCAL_ARCHIVE" ]; then
  rm -- "$LOCAL_ARCHIVE"
fi

mkdir -p "$ARIANG_HOME"
unzip -q "$ARCHIVE" -d "$ARIANG_HOME"

ARIANG_BUNDLE="$(find "$ARIANG_HOME/js" -maxdepth 1 -type f -name 'aria-ng-*.min.js' -print -quit)"
if [ -z "$ARIANG_BUNDLE" ] || ! grep -q 'rpcHost:""' "$ARIANG_BUNDLE" \
  || ! grep -q 'rpcPort:"6800"' "$ARIANG_BUNDLE" \
  || ! grep -q 'protocol:"http"' "$ARIANG_BUNDLE"; then
  echo "AriaNg ${ARIANG_VERSION} bundle has unexpected RPC defaults" >&2
  exit 1
fi
sed -i \
  -e 's@rpcHost:""@rpcHost:location.hostname@' \
  -e 's@rpcPort:"6800"@rpcPort:location.port||(location.protocol==="https:"?"443":"80")@' \
  -e 's@protocol:"http"@protocol:location.protocol.slice(0,-1)@' \
  "$ARIANG_BUNDLE"

mkdir -p /run/nginx /run/aria2 /data/downloads/aria2 \
  /data/logs/aria2 /data/logs/nginx /var/log/nginx
