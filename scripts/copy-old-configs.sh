#!/usr/bin/env bash
# Archives the configs of the stopped old-* containers, then copies them into
# CONFIG_PATH. The originals are only read, so they remain your rollback.
# Run from the repo folder: sudo bash scripts/copy-old-configs.sh
set -euo pipefail
cd "$(dirname "$0")/.."
[ "$(id -u)" = 0 ] || { echo "Run this with sudo."; exit 1; }
. ./.env

backup="../backups/$(date +%F-%H%M)"

# old container | folder inside it | new folder under CONFIG_PATH
map="
sonarr                 /config     sonarr
radarr                 /config     radarr
lidarr                 /config     lidarr
bazarr                 /config     bazarr
prowlarr               /config     prowlarr
transmission-wireguard /config     transmission
transmission-wireguard /wg-config  wireguard
"

source_of() {
  docker inspect --type container -f \
    "{{range .Mounts}}{{if eq .Destination \"$2\"}}{{.Source}}{{end}}{{end}}" "old-$1"
}

# Check everything before writing anything
while read -r app inside name; do
  [ -n "$app" ] || continue
  if [ "$(docker inspect --type container -f '{{.State.Running}}' "old-$app")" != false ]; then
    echo "old-$app must exist and be stopped first. See docs/stage-4-switch-over.md"; exit 1
  fi
  from=$(source_of "$app" "$inside")
  [ -d "$from" ] || { echo "Can't find the config folder of old-$app: '$from'"; exit 1; }
  if [ -n "$(ls -A "$CONFIG_PATH/$name" 2>/dev/null)" ]; then
    echo "$CONFIG_PATH/$name already has files in it. Move them away first."; exit 1
  fi
done <<< "$map"

mkdir -p "$backup"
chmod 700 "$backup" # the archives contain API keys and your VPN key

while read -r app inside name; do
  [ -n "$app" ] || continue
  from=$(source_of "$app" "$inside")
  echo "$from -> $CONFIG_PATH/$name"
  tar -C "$from" -czf "$backup/$name.tar.gz" .
  tar -tzf "$backup/$name.tar.gz" > /dev/null
  mkdir -p "$CONFIG_PATH/$name"
  cp -a "$from/." "$CONFIG_PATH/$name/"
done <<< "$map"

# Old setups may have run Prowlarr as another user
chown -R "$PUID:$PGID" "$CONFIG_PATH/prowlarr"
chmod -R go-rwx "$CONFIG_PATH/wireguard"

[ -f "$CONFIG_PATH/wireguard/$WG_CONFIG" ] ||
  { echo "WG_CONFIG=$WG_CONFIG is not in $CONFIG_PATH/wireguard. Fix .env before you start the stack."; exit 1; }
echo "Done. Archives are in $backup"
