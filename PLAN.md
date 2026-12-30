# aria2 implementation record

## Service contract

The single image contains aria2c, nginx, and a pinned AriaNg static web UI. nginx serves the UI on `SERVICE_PORT` (default 80) and proxies `/jsonrpc` and `/rpc` to aria2c on `RPC_PORT` (default 6800). aria2c also listens directly on the RPC port. BitTorrent peer and DHT traffic use port 6888.

Configuration persists under `/config`; downloads and logs persist under `/data`. Startup seeds the aria2 and nginx configs, validates configured ports, applies an optional RPC secret, refreshes trackers without blocking startup on network failure, waits for aria2 RPC readiness, and supervises both services.

## Verification record

- Built the final source snapshot for `linux/amd64` and `linux/arm64` with Docker Buildx. The arm64 OCI index reported `linux/arm64`. The AriaNg 1.3.15 archive used by the final builds matched the pinned SHA-256.
- Default runtime reached `healthy`; the UI and `/health` returned HTTP 200; direct and proxied `aria2.getVersion` returned aria2 1.37.0. Restart preserved service behavior.
- Custom runtime with `SERVICE_PORT=18080`, `RPC_PORT=16800`, and RPC authentication reached `healthy`; UI and `/health` returned HTTP 200; token-authenticated `aria2.getVersion` returned aria2 1.37.0 with HTTP 200.
- ShellCheck passed for `05-custom.sh` and `start-aria2` through the test/lint gate. The complete repo Bash and sh syntax gate passed.
