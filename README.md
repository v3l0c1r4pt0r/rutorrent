# rtorrent + ruTorrent (Docker)

Minimal, Alpine-based Docker setup for [rtorrent](https://github.com/rakshasa/rtorrent) with the [ruTorrent](https://github.com/Novik/ruTorrent) web UI, orchestrated with Docker Compose.

## Design

```
Browser
  └─► ruTorrent  (nginx + php-fpm, port 8888)
        └─► rtorrent  (raw SCGI, port 8080 — internal only)
```

Two containers on a private bridge network:

- **rtorrent** — Alpine + rtorrent + tmux. rtorrent runs inside a tmux session so you can attach to its curses UI. Exposes a raw SCGI port (8080) on the internal network only — never reachable from the host.
- **ruTorrent** — Alpine + nginx + php-fpm + ruTorrent 4.3.3. Talks to rtorrent directly over SCGI (`fsockopen`). Served on host port 8888.

Two volumes are used:
- **session** — rtorrent state (resume data, torrent files). Persists torrent progress across restarts.
- **downloads** — completed and in-progress downloads. Shared between both containers (read-write for rtorrent, read-only for ruTorrent).

## Repository layout

```
.
├── docker-compose.yml
├── rtorrent/
│   ├── Dockerfile
│   ├── rtorrent.rc
│   └── entrypoint.sh
└── rutorrent/
    ├── Dockerfile
    ├── nginx.conf
    ├── php-fpm.conf
    ├── rutorrent.conf
    └── entrypoint.sh
```

## Usage

### Build and start

```bash
docker compose up -d --build
```

ruTorrent will be available at **http://localhost:8888**.

### Attach to the rtorrent console

```bash
docker exec -it rtorrent tmux attach -t rtorrent
```

Detach without stopping rtorrent: `Ctrl+B D`.

### Stop

```bash
docker compose down
```

## Configuration

### Downloads directory

By default a named Docker volume is used for downloads. To use an existing directory or partition on the host, replace the `downloads` volume definition in `docker-compose.yml`:

```yaml
volumes:
  session:
  downloads:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /your/path/here
```

### rtorrent settings

Edit `rtorrent/rtorrent.rc`. Key defaults:

| Setting | Value |
|---|---|
| Session directory | `/session` |
| Download directory | `/downloads` |
| BitTorrent port | 6881 TCP+UDP |
| SCGI port | 8080 (internal only) |
| DHT | enabled |
| Encryption | enabled |

### ruTorrent version

The ruTorrent version is set as a build argument in `rutorrent/Dockerfile`:

```bash
docker compose build --build-arg RUTORRENT_VERSION=4.3.3 rutorrent
```

### RTORRENT_HOST / RTORRENT_PORT

The ruTorrent container resolves the rtorrent service by its Docker Compose service name. Override via environment variables in `docker-compose.yml` if you rename the service or change the SCGI port:

```yaml
environment:
  RTORRENT_HOST: rtorrent
  RTORRENT_PORT: "8080"
```

## Ports

| Port | Protocol | Description |
|---|---|---|
| 6881 | TCP + UDP | BitTorrent / DHT (host-exposed) |
| 8888 | TCP | ruTorrent web UI (host-exposed) |
| 8080 | TCP | rtorrent SCGI — internal network only |

## Notes

- If the rtorrent container was killed uncleanly, the entrypoint automatically removes the stale `/session/rtorrent.lock` on startup.
- The SCGI port (8080) is intentionally not published to the host. It has no authentication — restrict access at the network level if needed.
- The RSS plugin JS warning visible in the browser console is a cosmetic ruTorrent bug and does not affect functionality.
