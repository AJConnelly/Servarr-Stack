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

## 3. Set up Chaptarr

Open port `8789`.

1. **Create the login.** Change **Authentication Method** to **Forms (Login Page)**, set a username and password, and save.
2. **Turn on renaming.** In **Settings > Media Management > Book Naming**, tick **Rename Books** on both the **Audiobooks** and **eBooks** tabs, then save. This gives each book its own folder, which Audiobookshelf needs.
3. **Add two root folders** on the same page: `/data/media/books/audiobooks` on the **Audiobooks** tab, and `/data/media/books/ebooks` on the **eBooks** tab.
4. **Add Transmission** in **Settings > Download Clients**: host `transmission-wireguard`, port `9091`, audiobook category `chaptarr-audiobooks`, ebook category `chaptarr-ebooks`.
5. **Copy the API key** from **Settings > General**.

Chaptarr may warn that a category folder doesn't exist. Transmission only creates it with the first download. To clear the warning now:

```bash
docker exec -u "$PUID:$PGID" chaptarr mkdir -p /data/completed/chaptarr-audiobooks /data/completed/chaptarr-ebooks
```

## 4. Connect Prowlarr

Open port `9696`, go to **Settings > Apps** and add **Readarr**. Prowlarr has no Chaptarr entry, but this one works because Chaptarr is a Readarr fork.

| Field | Value |
| --- | --- |
| Prowlarr Server | `http://prowlarr:9696` |
| Readarr Server | `http://chaptarr:8789` |
| API Key | From Chaptarr |

Save, then choose **Sync App Indexers**. Only indexers that carry books appear in Chaptarr.

## 5. Set up Audiobookshelf

Open port `13378`, create the root user, then add one library for `/audiobooks` and one for `/ebooks`.

## 6. Check it

- [ ] An audiobook goes from search to import, and plays in Audiobookshelf
- [ ] An ebook opens in Audiobookshelf

## Adding your own files

Add the book in Chaptarr first. Then use **Upload** in Audiobookshelf, which saves the file in the right place with the right owner. In Chaptarr, go to **Unmapped Files** and choose **Refresh Files**. If the book is still listed, select it and choose **Retry Match**.

## Rollback

```bash
docker compose rm -sf chaptarr audiobookshelf
```

Then empty `COMPOSE_PROFILES` in `.env`. The other apps are not affected.
