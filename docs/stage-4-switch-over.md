# Stage 4: back up, restore and switch over

The apps are offline from step 2 until step 4. Finish [stage 3](stage-3-test.md) first, including its cleanup. Run everything in the same terminal, from `~/docker/servarr/stack`.

## 1. Check before you start

```bash
cd ~/docker/servarr/stack
. ./.env
docker exec sonarr ls /data/media      # your media folders: the storage is mounted
sudo du -shc $(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/config"}}{{.Source}} {{end}}{{end}}' sonarr radarr lidarr bazarr prowlarr transmission-wireguard)
df -h .
```

You need free space for about twice the `du` total. Don't pull new images now: keeping the current ones means the same app versions before and after.

## 2. Stop the old containers and set them aside

```bash
OLD="autoheal transmission-wireguard sonarr radarr lidarr bazarr prowlarr flaresolverr"
docker stop $OLD
for c in $OLD; do docker update --restart=no $c && docker rename $c old-$c; done
docker ps -a --filter name=old-
```

All eight should be listed as `Exited`.

## 3. Back up and copy the settings

```bash
sudo bash scripts/copy-old-configs.sh
```

The script finds each old config folder from the container itself, archives it to `../backups`, and copies it to `../config`. It doesn't change the originals. Stop here if it reports a problem.

## 4. Start the new stack

```bash
docker compose up -d --pull never
docker compose ps
```

Transmission shows `healthy` after a minute or two.

## 5. Check it

The two addresses must be different. The first is the VPN, the second is yours:

```bash
docker exec transmission-wireguard curl -s https://ipinfo.io/ip; echo
curl -s https://ipinfo.io/ip; echo
```

- [ ] Sonarr, Radarr and Lidarr show their libraries and history
- [ ] Prowlarr shows its indexers, and **Test All** passes for indexers and apps
- [ ] Transmission lists its torrents
- [ ] **Test** passes for the download client in Sonarr, Radarr and Lidarr
- [ ] Bazarr shows subtitles for an existing show
- [ ] One new download goes from search to import. `stat` on the imported file shows `Links: 2`

If your apps reach each other by the server's IP and port, that still works. You can switch them to names later, such as `transmission-wireguard`, port `9091`.

## Rollback

```bash
docker compose down
for c in $OLD; do docker rename old-$c $c; done
docker update --restart=always autoheal transmission-wireguard
docker update --restart=unless-stopped sonarr radarr lidarr bazarr prowlarr flaresolverr
docker start $OLD
```

The old containers still have their own settings. They won't know about anything the new stack did.

Before a second attempt, move the copied folders out of `../config`.
