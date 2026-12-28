# Stage 6: remove the old containers and tidy up

Wait until the new stack has run for about a week and has come back by itself after a reboot. After this stage, the rollback in stage 4 no longer works.

## 1. Check the backup

```bash
cd ~/docker/servarr
sudo sh -c 'for f in backups/*/*.tar.gz; do tar -tzf "$f" > /dev/null && echo "OK $f"; done'
```

You should see seven files marked `OK` for each backup. Copy the backup folder to another machine too. It contains API keys and your VPN key, so keep it private.

## 2. Remove the old containers

```bash
docker ps -a --filter name=old-
docker rm $(docker ps -aq --filter name=^old-)
```

Then delete the old stacks in Portainer: autoheal, transmission-wireguard, sonarr, radarr, lidarr, bazarr and prowlarr. Don't delete the `servarr` stack, which is the new one.

## 3. Archive the old folders

Look before you move anything. Recent dates mean something still uses the folder:

```bash
cd ~/docker
ls -ld --time-style=long-iso plexbox sonarr bazarr prowlarr Servarr-Stack
git -C Servarr-Stack status --short
```

If `git status` lists files, you have edits in the old clone that are not in the repo. They are kept in the archive. Then:

```bash
sudo mv plexbox sonarr bazarr prowlarr Servarr-Stack servarr/archive/
docker compose -f servarr/stack/docker-compose.yml ps
```

If Prowlarr's old settings were under `/data/compose` on the host, leave that folder until step 1 has passed. It is not part of the archive above.

Delete `servarr/archive` when you no longer want it.
