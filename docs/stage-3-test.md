# Stage 3: test beside the live stack

Your live containers keep running. The test copy has its own names, ports, configs and scratch media folder.

## 1. Create the folder and clone the repo

```bash
mkdir -p ~/docker/servarr/{config,backups,archive}
cd ~/docker/servarr
git clone https://github.com/AJConnelly/Servarr-Stack.git stack
cd stack
cp .env.example .env
nano .env
```

**Manual change:** set `PUID`, `PGID`, `MEDIA_PATH` and `WG_CONFIG`. Leave the rest.

Check the file. This prints `OK`, or names the variable that is missing:

```bash
docker compose config --quiet && echo OK
```

## 2. Create the scratch folder

This uses the live Sonarr container to create `servarr-test` in your media root, as your media user.

```bash
. ./.env
docker exec -u "$PUID:$PGID" sonarr mkdir -p /data/servarr-test/completed /data/servarr-test/media/tv /data/servarr-test/media/movies
```

Load `.env` with `. ./.env` as shown. Don't `export` the variables, because exported values would override `test.env`.

## 3. Start the test copy

```bash
servarr_test() { docker compose --env-file .env --env-file test.env "$@"; }
servarr_test config | grep -E 'container_name|published|source'
```

Every container name should start with `test-`, and every media path should contain `servarr-test`. If so:

```bash
servarr_test up -d sonarr radarr lidarr bazarr prowlarr
servarr_test ps
```

Always list the apps, as above. That leaves out Transmission, which can't share your live VPN key, and autoheal.

Don't restore your real settings into this copy. A restored app could control your live Transmission.

## 4. Check it

Open each app at your server's address: Sonarr `:18989`, Radarr `:17878`, Lidarr `:18686`, Bazarr `:16767`, Prowlarr `:19696`.

Then check permissions and hardlinks. This should print `2 links`:

```bash
docker exec -u "$PUID:$PGID" test-sonarr sh -c '
  cd /data && echo test > completed/a && ln completed/a media/tv/b &&
  stat -c "%h links, owner %u:%g" media/tv/b'
```

## 5. Remove the test copy

```bash
servarr_test down
sudo rm -r ../test-config
docker exec -u "$PUID:$PGID" sonarr rm -r /data/servarr-test
```

`down` only affects the test copy.
