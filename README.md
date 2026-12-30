# Servarr Stack

One Docker Compose file for Sonarr, Radarr, Lidarr, Bazarr, Prowlarr, FlareSolverr and Transmission, with one `.env` file for its settings. Audiobooks, ebooks and Plex are optional.

Only Transmission's traffic goes through the WireGuard VPN. The other apps use your normal connection. Downloads and media share a single mount, so imports can be hardlinks instead of copies.

| App | Default port | Runs |
| --- | --- | --- |
| Sonarr (TV) | 8989 | Always |
| Radarr (movies) | 7878 | Always |
| Lidarr (music) | 8686 | Always |
| Bazarr (subtitles) | 6767 | Always |
| Prowlarr (indexers) | 9696 | Always |
| FlareSolverr | 8191 | Always |
| Transmission with WireGuard | 9091 | Always |
| autoheal (restarts Transmission if the VPN stalls) | None | Always |
| Chaptarr (books) | 8789 | With `COMPOSE_PROFILES=books` |
| Audiobookshelf (audiobook and ebook player) | 13378 | With `COMPOSE_PROFILES=books` |
| Plex | 32400 | With `COMPOSE_PROFILES=plex` |

**Moving from existing containers?** Follow these in order instead of the install steps below:

1. [Test beside the live stack](docs/stage-3-test.md)
2. [Back up, restore and switch over](docs/stage-4-switch-over.md)
3. [Add audiobooks and ebooks](docs/stage-5-books.md)
4. [Remove the old containers](docs/stage-6-clean-up.md)

## Install

You need Docker with Docker Compose, and a WireGuard `.conf` file from your VPN provider.

**1. Clone the repo**

```bash
mkdir -p servarr/config/wireguard && cd servarr
git clone https://github.com/AJConnelly/Servarr-Stack.git stack
cd stack
cp .env.example .env
```

**2. Edit `.env`**

| Variable | What to set |
| --- | --- |
| `TZ` | Your timezone, such as `America/Denver` |
| `PUID`, `PGID` | The user and group that own your media files |
| `MEDIA_PATH` | The root folder for downloads and media |
| `WG_CONFIG` | The file name of your WireGuard config |

The other values work as they are. `.env.example` explains each one.

**3. Add your VPN config**

Put the `.conf` file in `servarr/config/wireguard/`.

**4. Create the media folders**

Create these inside `MEDIA_PATH`, as the user from `PUID`. Transmission can't write to folders owned by someone else.

```bash
mkdir -p completed incomplete watch media/movies media/tv media/music
```

**5. Start it**

```bash
docker compose up -d
```

A container refuses to start if its media folder is missing. That is deliberate: it stops the apps from writing to local disk when network storage isn't mounted.

## Connect the apps

The apps reach each other by service name, not by `localhost`. Set a login in each app first.

| In | Add | Host or URL |
| --- | --- | --- |
| Sonarr, Radarr, Lidarr | Download client: Transmission | `transmission-wireguard`, port `9091` |
| Prowlarr | Indexer proxy: FlareSolverr | `http://flaresolverr:8191/` |
| Prowlarr | App: Sonarr | `http://sonarr:8989` |
| Prowlarr | App: Radarr | `http://radarr:7878` |
| Prowlarr | App: Lidarr | `http://lidarr:8686` |
| Bazarr | Sonarr and Radarr | `sonarr` port `8989`, `radarr` port `7878` |

For each app in Prowlarr, the Prowlarr server is `http://prowlarr:9696`.

Root folders are `/data/media/tv`, `/data/media/movies` and `/data/media/music`. Bazarr sees TV as `/tv` and movies as `/movies`, so add path mappings there from `/data/media/tv` to `/tv` and from `/data/media/movies` to `/movies`.

## Folder layout

```text
servarr/
├─ stack/        this repo and your .env
└─ config/       each app's settings, plus wireguard/

MEDIA_PATH/
├─ completed/    finished downloads, one subfolder per app
├─ incomplete/
├─ watch/
└─ media/
   ├─ movies/  tv/  music/
   └─ books/     audiobooks/ and ebooks/, only for the books option
```

## Update

Back up `config/` first. App databases can't be moved back to an older version.

```bash
git pull
docker compose pull
docker compose up -d
```

## If Transmission keeps restarting

If `docker logs transmission-wireguard` stops at `Wireguard is up - new IP:` and then starts over, the VPN isn't passing traffic. Check these with your VPN provider:

1. Your account still has paid time.
2. The key in your `.conf` file is still listed as one of your devices.
3. The server in the file is online.

If you need a new config, put it in `CONFIG_PATH/wireguard/`, set `WG_CONFIG` to its file name, and start Transmission again:

```bash
docker compose up -d --force-recreate transmission-wireguard
```

`(healthy)` only means the VPN works. Transmission's page can take a little longer to load.

## Upgrading from an earlier version of this repo

App settings used to be stored inside the repo folder. Stop the stack, then move them into `CONFIG_PATH`: `transmission-wireguard` becomes `transmission`, `wireguard-configs` becomes `wireguard`, `plex-media-server` becomes `plex`, and the rest keep their names. `LOCAL_NETWORK` is gone because the Transmission image doesn't use it. Plex is now off unless you set `COMPOSE_PROFILES=plex`.

## Built with

[Transmission with WireGuard](https://github.com/haugene/docker-transmission-wireguard), [LinuxServer.io images](https://docs.linuxserver.io/images-by-category/), [FlareSolverr](https://github.com/FlareSolverr/FlareSolverr), [autoheal](https://github.com/willfarrell/docker-autoheal), [Chaptarr](https://github.com/Chaptarr/chaptarr) and [Audiobookshelf](https://github.com/advplyr/audiobookshelf).
