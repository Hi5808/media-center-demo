# Media center demo

A runnable copy of the [media-center-guide](https://github.com/Hi5808/media-center-guide) stack, plus the stream bridge, a GStreamer TorrServer, and the browser player fallback.

It runs on a normal Linux machine with Docker. Published ports bind to `BIND_IP` from `.env`, so the same files work on localhost or on a Tailscale address.

## Requirements

- Docker Engine with the Compose plugin
- A clone of media-center-guide
- amd64 or arm64

## Start

```bash
git clone https://github.com/Hi5808/media-center-guide.git
git clone https://github.com/Hi5808/media-center-demo.git
cd media-center-demo
cp .env.example .env
```

Set `BIND_IP` to the address browsers will use. Add that host to `HOMEPAGE_ALLOWED_HOSTS`, for example `192.168.1.20:7575`. Set `GUIDE_DIR` if the guide checkout is not `../media-center-guide`.

```bash
./up.sh
```

The first run seeds `CONFIG_ROOT/homepage` from `homepage/`. Later edits to the live config are left alone.

## After the apps create their keys

Each *arr app, Seerr, and Jellyfin makes an API key on first start. Put those keys in `.env` (`PROWLARR_API_KEY`, `SEERR_API_KEY`, `JELLYFIN_API_KEY`, `SONARR_API_KEY`, `RADARR_API_KEY`) and run `./up.sh` again. Homepage reads them as `HOMEPAGE_VAR_*`. The stream bridge uses the Prowlarr key.

Jellyfin and Seerr can use the user `Demo` with an empty password. The *arr apps and Homepage have no login. Transmission uses the username `Demo` with authentication off when `DL_PASS` is empty.

## What is extra vs the guide

| Piece | Role |
|---|---|
| `torrserver/` | TorrServer MatriX.152 gst build, with GStreamer and ffmpeg, for the machine's architecture |
| `player-proxy/` | Publishes port 8090. Apple's video engine plays the original HEVC stream. Other browsers get H.264 Baseline and AAC |
| `bridge/` | Seerr approval to Prowlarr to TorrServer. TorrServer search uses every enabled Prowlarr torrent indexer |
| `homepage/` | Watch, Stream, and Library, plus the system stats and centered clock |

`CONFIG_ROOT` and `DATA_ROOT` hold the live app data. They are not part of this repo.
