# aria2 — the product

A self-hosted download service in one Alpine-based image. aria2c provides HTTP, HTTPS, FTP, SFTP, BitTorrent, and Metalink downloads through JSON-RPC. nginx serves AriaNg and proxies browser RPC requests. BitTorrent peer traffic uses port 6888.

## Runtime design

The image includes aria2c, nginx, and a pinned AriaNg release. At first start, the entrypoint seeds `/config/aria2/aria2.conf` and `/config/nginx/nginx.conf`. The service init script applies `RPC_PORT`, `RPC_SECRET`, and `SERVICE_PORT`, attempts a tracker refresh without blocking startup on network failure, and validates nginx configuration.

The launcher starts aria2c, checks its JSON-RPC endpoint until it responds, then starts nginx. Both processes remain supervised; if either exits, the launcher fails so the container health and restart policies can respond. AriaNg derives its RPC host, port, and protocol from the page URL, which supports normal Docker port mappings and TLS reverse proxies.

## Persistent data

- `/config/aria2/aria2.conf`: aria2 settings and session path.
- `/config/nginx/nginx.conf`: nginx web and RPC proxy settings.
- `/data/downloads/aria2`: downloaded files.
- `/data/logs/aria2` and `/data/logs/nginx`: service logs.

RPC authentication is optional through `RPC_SECRET`. When enabled, configure the same secret in AriaNg's connection settings.
