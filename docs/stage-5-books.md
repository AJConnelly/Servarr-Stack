# Stage 5: audiobooks and ebooks

Chaptarr finds and organizes books. Audiobookshelf plays and reads them. Start this once stage 4 has been working for a few days.

Chaptarr is beta software. Point it only at the new folders below, not at a library you can't replace.

## 1. Create the folders

```bash
cd ~/docker/servarr/stack
. ./.env
docker exec -u "$PUID:$PGID" sonarr mkdir -p /data/media/books/audiobooks /data/media/books/ebooks
sudo mkdir -p "$CONFIG_PATH"/chaptarr "$CONFIG_PATH"/audiobookshelf/{config,metadata}
sudo chown -R "$PUID:$PGID" "$CONFIG_PATH"/chaptarr "$CONFIG_PATH"/audiobookshelf
```

## 2. Turn them on

**Manual change:** set `COMPOSE_PROFILES=books` in `.env`. Then:

```bash
docker compose up -d
docker compose ps
```

## 3. Connect them

**Chaptarr**, port `8789`:

1. Create the login.
2. Add the root folders `/data/media/books/audiobooks` and `/data/media/books/ebooks`.
3. Add Transmission as a download client: host `transmission-wireguard`, port `9091`, category `chaptarr`.
4. Copy the API key from **Settings > General**.

**Prowlarr**, port `9696`: go to **Settings > Apps** and add **Readarr**. Prowlarr has no Chaptarr entry, but its Readarr one works because Chaptarr is a Readarr fork. Use `http://chaptarr:8789` as the server and `http://prowlarr:9696` as the Prowlarr server, and paste the API key.

**Audiobookshelf**, port `13378`: create the admin account, then add one library for `/audiobooks` and one for `/ebooks`.

## 4. Check it

- [ ] One audiobook and one ebook go from search to import
- [ ] Both open in Audiobookshelf

## Rollback

```bash
docker compose rm -sf chaptarr audiobookshelf
```

Then empty `COMPOSE_PROFILES` in `.env`. The other apps are not affected.
