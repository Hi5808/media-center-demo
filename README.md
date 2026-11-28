# Media center demo

A self-contained media center. One repository, one compose file, Docker. Published ports bind to `BIND_IP` from `.env`, so the same files work on localhost or on a Tailscale address.

## Requirements

- Docker Engine with the Compose plugin
- amd64 or arm64

## Start

```bash
git clone https://github.com/Hi5808/media-center-demo.git
cd media-center-demo
cp .env.example .env
```

Set `BIND_IP` to the address browsers will use. Add that host to `HOMEPAGE_ALLOWED_HOSTS`, for example `192.168.1.20:7575`.

```bash
./up.sh
```

The first run seeds `CONFIG_ROOT/homepage` from `homepage/`. Later edits to the live config are left alone.

## After the apps create their keys

Each *arr app, Seerr, and Jellyfin makes an API key on first start. Put those keys in `.env` (`PROWLARR_API_KEY`, `SEERR_API_KEY`, `JELLYFIN_API_KEY`, `SONARR_API_KEY`, `RADARR_API_KEY`) and run `./up.sh` again. Homepage reads them as `HOMEPAGE_VAR_*`. The stream bridge uses the Prowlarr key.

The indexer seed adds 1337x, EZTV, kickasstorrents.ws, LimeTorrents, Nyaa.si, RuTor, The Pirate Bay, Torrent Downloads, TorrentProject2, and YTS. 1337x, EZTV, kickasstorrents.ws, and Torrent Downloads are tagged for FlareSolverr. Writing the search list into TorrServer clears its loaded torrents.

Jellyfin and Seerr can use the user `Demo` with an empty password. The *arr apps and Homepage have no login. Transmission uses the username `Demo` with authentication off when `DL_PASS` is empty.

## Pieces

| Piece | Role |
|---|---|
| Transmission, Sonarr, Radarr, Prowlarr | Download library |
| Jellyfin | Playback of the kept library |
| Seerr | Search and request |
| FlareSolverr | Cloudflare-protected indexers |
| `torrserver/` | TorrServer MatriX.152 with GStreamer and ffmpeg, built for this machine |
| `player-proxy/` | Publishes port 8090. Apple's video engine plays the original HEVC stream. Other browsers get H.264 Baseline and AAC |
| `bridge/` | Seerr approval to Prowlarr to TorrServer. TorrServer search uses every enabled Prowlarr torrent indexer |
| `seed/` | Adds ten public indexers on startup and points TorrServer search at them |
| `homepage/` | Watch, Stream, and Library, plus the system stats and centered clock |

`CONFIG_ROOT` and `DATA_ROOT` hold the live app data. They are not part of this repo.
