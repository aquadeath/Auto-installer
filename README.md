# 🎬 Media Server Stack

A complete media server setup with Docker, VPN protection, and a slick dashboard.

## What's Included

- **qBittorrent** - Torrent downloads (VPN protected)
- **Sonarr** - TV show management
- **Radarr** - Movie management
- **Prowlarr** - Indexer management
- **Overseerr** - Request movies/TV via web UI
- **Bazarr** - Subtitle management
- **Lidarr** - Music management
- **Gluetun** - VPN tunnel (Proton VPN)
- **Dashboard** - Web control panel with status monitoring

## Quick Install

```bash
# Clone the repo
git clone https://github.com/YOUR_USER/media-server.git ~/media-server
cd ~/media-server

# Run installer (will ask for VPN credentials)
bash install.sh
```

## Automated Install (CI/CD)

```bash
VPN_USER=your_vpn_user VPN_PASS=your_vpn_pass bash install.sh --skip-prompts
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `VPN_USER` | (prompted) | Proton VPN username |
| `VPN_PASS` | (prompted) | Proton VPN password |
| `VPN_COUNTRY` | Netherlands | VPN server country |
| `TZ` | Europe/London | Timezone |

## Services

| Port | Service | URL |
|------|---------|-----|
| 8080 | qBittorrent | http://localhost:8080 |
| 8989 | Sonarr | http://localhost:8989 |
| 7878 | Radarr | http://localhost:7878 |
| 9696 | Prowlarr | http://localhost:9696 |
| 5055 | Overseerr | http://localhost:5055 |
| 6767 | Bazarr | http://localhost:6767 |
| 8686 | Lidarr | http://localhost:8686 |

## Media Folders

```
~/media/
├── tv/          # TV shows
├── movies/     # Movies
├── music/       # Music
└── downloads/  # Incoming downloads
```

## VPN Protection

All download traffic routes through Proton VPN. If VPN drops, downloads stop automatically.

## First Setup

1. Visit http://localhost:5055 for Overseerr (create admin account)
2. Add download client (qBittorrent) to Sonarr/Radarr:
   - Host: `qbittorrent` (Docker service name)
   - Port: `8080`
3. Add indexers to Prowlarr
4. Connect Overseerr to Sonarr/Radarr

## Commands

```bash
cd ~/docker

# Start all services
docker compose up -d

# Stop all services
docker compose down

# Restart all services
docker compose restart

# View logs
docker compose logs -f

# Update images
docker compose pull && docker compose up -d
```

## Requirements

- Linux (Ubuntu/Debian tested)
- Docker & Docker Compose
- Proton VPN account

## License

MIT
