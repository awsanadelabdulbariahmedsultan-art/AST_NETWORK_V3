# AST Network V3.5 — VPS Node, Blockscout, Supabase & Release Guide

## 1. Recommended VPS Specs (Do NOT use Storage VPS)
- **OS:** Ubuntu 24.04 LTS (64-bit)
- **RAM:** 8 GB minimum
- **CPU:** 4 vCPU minimum
- **Storage:** 120–200 GB SSD/NVMe (fast IOPS)
- **Domain:** `explorer.awsansultan.tech` pointing to VPS IPv4 (with HTTPS via Nginx/Caddy)

## 2. Install Docker & Firewall on Ubuntu 24.04
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y docker.io docker-compose-plugin nginx certbot python3-certbot-nginx ufw
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

## 3. Configure Blockscout for AST Network (Chain ID `9041993` / `0x89f849`)
```bash
cd infra/blockscout
cp .env.blockscout.example .env
# Generate a strong secret key and strong DB password:
openssl rand -hex 64
nano .env
docker compose up -d
```

## 4. Enable HTTPS Reverse Proxy (Never expose HTTP RPC or serveo.net directly)
Point `explorer.awsansultan.tech` to your VPS IP, then configure Nginx to proxy to `http://127.0.0.1:4000` and run:
```bash
sudo certbot --nginx -d explorer.awsansultan.tech
```

## 5. MetaMask Network Parameters
- **Network Name:** `AST Network`
- **Chain ID:** `9041993` (Hex: `0x89f849`)
- **Currency Symbol:** `AST`
- **Block Explorer URL:** `https://explorer.awsansultan.tech`
