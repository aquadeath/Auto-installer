#!/bin/bash
# Media Server Installer
# Usage: curl -fsSL <script-url> | bash
# Or: bash <(curl -fsSL <script-url>) --prompt

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}   Media Server Installer${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Check if running with --skip-prompts for automated installs
SKIP_PROMPTS=false
[[ "$1" == "--skip-prompts" ]] && SKIP_PROMPTS=true

# Prompt for VPN credentials if not set
if [[ -z "$VPN_USER" ]]; then
    echo -e "${YELLOW}Proton VPN Username:${NC}"
    read -r VPN_USER
fi

if [[ -z "$VPN_PASS" ]]; then
    echo -e "${YELLOW}Proton VPN Password:${NC}"
    read -rs VPN_PASS
    echo ""
fi

# Set defaults
VPN_COUNTRY="${VPN_COUNTRY:-Netherlands}"
TZ="${TZ:-Europe/London}"

echo ""
echo -e "${GREEN}Installing...${NC}"

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
    echo -e "${YELLOW}Docker installed. Please log out and back in, then run this script again.${NC}"
    exit 0
fi

# Create directories
mkdir -p ~/media/{tv,movies,music,downloads}
mkdir -p ~/docker

# Create docker-compose.yml from template
cat > ~/docker/docker-compose.yml << 'DOCKEREOF'
services:
  gluetun:
    image: qmcgaw/gluetun:latest
    container_name: gluetun
    environment:
      - VPN_SERVICE_PROVIDER=protonvpn
      - OPENVPN_USER=VPN_USER_PLACEHOLDER
      - OPENVPN_PASSWORD=VPN_PASS_PLACEHOLDER
      - SERVER_COUNTRIES=VPN_COUNTRY_PLACEHOLDER
    volumes:
      - ./gluetun:/gluetun
    ports:
      - "8080:8080"
      - "8989:8989"
      - "7878:7878"
      - "9696:9696"
      - "6767:6767"
      - "8686:8686"
    restart: unless-stopped
    cap_add:
      - NET_ADMIN
    networks:
      - vpn

  qbittorrent:
    image: linuxserver/qbittorrent:latest
    container_name: qbittorrent
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=TZ_PLACEHOLDER
      - WEBUI_PORT=8080
    volumes:
      - ./qbittorrent:/config
      - ~/media/downloads:/downloads
    network_mode: container:gluetun
    restart: unless-stopped

  sonarr:
    image: linuxserver/sonarr:latest
    container_name: sonarr
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=TZ_PLACEHOLDER
    volumes:
      - ./sonarr:/config
      - ~/media/tv:/tv
      - ~/media/downloads:/downloads
    network_mode: container:gluetun
    restart: unless-stopped

  radarr:
    image: linuxserver/radarr:latest
    container_name: radarr
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=TZ_PLACEHOLDER
    volumes:
      - ./radarr:/config
      - ~/media/movies:/movies
      - ~/media/downloads:/downloads
    network_mode: container:gluetun
    restart: unless-stopped

  prowlarr:
    image: linuxserver/prowlarr:latest
    container_name: prowlarr
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=TZ_PLACEHOLDER
    volumes:
      - ./prowlarr:/config
      - ~/media/downloads:/downloads
    network_mode: container:gluetun
    restart: unless-stopped

  overseerr:
    image: linuxserver/overseerr:latest
    container_name: overseerr
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=TZ_PLACEHOLDER
    volumes:
      - ./overseerr:/config
    ports:
      - "5055:5055"
    restart: unless-stopped

  bazarr:
    image: linuxserver/bazarr:latest
    container_name: bazarr
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=TZ_PLACEHOLDER
    volumes:
      - ./bazarr:/config
      - ~/media/tv:/tv
      - ~/media/movies:/movies
    network_mode: container:gluetun
    restart: unless-stopped

  lidarr:
    image: linuxserver/lidarr:latest
    container_name: lidarr
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=TZ_PLACEHOLDER
    volumes:
      - ./lidarr:/config
      - ~/media/music:/music
      - ~/media/downloads:/downloads
    network_mode: container:gluetun
    restart: unless-stopped

networks:
  vpn:
    driver: bridge
DOCKEREOF

# Replace placeholders
sed -i "s/VPN_USER_PLACEHOLDER/$VPN_USER/g" ~/docker/docker-compose.yml
sed -i "s/VPN_PASS_PLACEHOLDER/$VPN_PASS/g" ~/docker/docker-compose.yml
sed -i "s/VPN_COUNTRY_PLACEHOLDER/$VPN_COUNTRY/g" ~/docker/docker-compose.yml
sed -i "s/TZ_PLACEHOLDER/$TZ/g" ~/docker/docker-compose.yml

echo "Starting containers..."
cd ~/docker && docker compose up -d

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}   ✅ Setup Complete!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "Services:"
echo "  qBittorrent: http://localhost:8080"
echo "  Sonarr:      http://localhost:8989"
echo "  Radarr:      http://localhost:7878"
echo "  Prowlarr:    http://localhost:9696"
echo "  Overseerr:   http://localhost:5055"
echo "  Bazarr:      http://localhost:6767"
echo "  Lidarr:      http://localhost:8686"
echo ""
echo "Media folders: ~/media/{tv,movies,music,downloads}"
