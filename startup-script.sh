#!/bin/bash

# Update system
apt-get update
apt-get upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
rm get-docker.sh

# Install Docker Compose
apt-get install -y docker-compose-plugin

# Create directory for WireGuard
mkdir -p /opt/wireguard
cd /opt/wireguard

# Get the public IP
PUBLIC_IP=$(curl -s http://metadata.google.internal/computeMetadata/v1/instance/network-interfaces/0/access-configs/0/external-ip -H "Metadata-Flavor: Google")

# Create docker-compose.yml with the public IP
cat > docker-compose.yml <<EOF
version: "3.8"
services:
  wg-easy:
    environment:
      - PUID=1000
      - PGID=33
      # Required: Public IP address
      - WG_HOST=${PUBLIC_IP}

      # Optional:
      - PASSWORD=superpass
      - WG_DEFAULT_DNS=8.8.8.8
      
    image: weejewel/wg-easy
    container_name: wg-easy
    volumes:
      - ~/.wg-easy:/etc/wireguard
    ports:
      - "51820:51820/udp"
      - "51821:51821/tcp"
    restart: unless-stopped
    cap_add:
      - NET_ADMIN
      - SYS_MODULE
    sysctls:
      - net.ipv4.ip_forward=1
      - net.ipv4.conf.all.src_valid_mark=1
EOF

# Start WireGuard
docker compose up -d

# Enable Docker to start on boot
systemctl enable docker

# Log completion
echo "WireGuard VPN setup completed at $(date)" >> /var/log/wireguard-setup.log
echo "Public IP: ${PUBLIC_IP}" >> /var/log/wireguard-setup.log
