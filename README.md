## 👋 Welcome to aria2 🚀

A self-contained Docker image running **aria2c**, nginx, and the AriaNg web UI. It supports HTTP, HTTPS, FTP, SFTP, BitTorrent, and Metalink downloads.

## Quick start

```shell
docker run -d \
  --restart unless-stopped \
  --name casjaysdevdocker-aria2 \
  -e TZ=America/New_York \
  -v /srv/docker/aria2/config:/config:z \
  -v /srv/docker/aria2/data:/data:z \
  -p 8080:80 \
  -p 6800:6800 \
  -p 6888:6888/tcp \
  -p 6888:6888/udp \
  casjaysdevdocker/aria2:latest
```

Open `http://localhost:8080`. AriaNg uses the browser page's host, port, and protocol for its RPC connection, so port mappings and HTTPS reverse proxies work without editing the bundled client.

## Configuration

| Variable | Default | Description |
|---|---:|---|
| `TZ` | `America/New_York` | Container timezone |
| `SERVICE_PORT` | `80` | nginx web UI and proxied RPC port |
| `RPC_PORT` | `6800` | aria2c RPC port |
| `RPC_SECRET` | empty | Optional aria2 RPC secret; enter the same secret in AriaNg's connection settings |
| `CUSTOM_TRACKER_URL` | empty | Optional comma-separated tracker URL list |

The first start seeds `/config/aria2/aria2.conf` and `/config/nginx/nginx.conf` from the image. Edit those files to change service settings. `RPC_PORT`, `RPC_SECRET`, and `SERVICE_PORT` are applied at startup. Use `/data/downloads/aria2` for downloads; logs are in `/data/logs/aria2` and `/data/logs/nginx`.

| Container port | Protocol | Purpose |
|---|---|---|
| `80` | TCP | AriaNg UI and nginx RPC proxy |
| `6800` | TCP | Direct aria2 JSON-RPC and WebSocket |
| `6888` | TCP/UDP | BitTorrent peers and DHT |

## Build from source

```shell
git clone https://github.com/casjaysdevdocker/aria2 "$HOME/Projects/github/casjaysdevdocker/aria2"
cd "$HOME/Projects/github/casjaysdevdocker/aria2"
buildx
```

The build downloads a pinned AriaNg release and checks its SHA-256 before installation. For restricted build networks, an already downloaded archive can be supplied at `rootfs/tmp/ariang-src/AriaNg-1.3.15.zip`; the same checksum is required.

## Authors

casjay: [GitHub](https://github.com/casjay)
casjaysdevdocker: [GitHub](https://github.com/casjaysdevdocker) · [Docker Hub](https://hub.docker.com/u/casjaysdevdocker)
