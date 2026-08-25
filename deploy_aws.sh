#!/bin/bash
# AME Bazaar Calling AI Agent - AWS Deployment & Migration Bootstrapper
# This script configures a fresh AWS EC2 Ubuntu instance to host the Dograh calling stack.

set -e

echo "=========================================================="
echo "    AME Bazaar Voice Agent AWS Deployment Bootstrapper    "
echo "=========================================================="

# 1. Allocate Swap Space (Critical for AWS Free Tier 1GB RAM)
if [ ! -f /swapfile ]; then
    echo "[*] Configuring 3 GB SWAP Space on SSD storage..."
    sudo fallocate -l 3G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
    echo "[+] SWAP Space configured successfully."
else
    echo "[*] SWAP Space already exists. Skipping."
fi

# 2. Update System & Install Core Packages
echo "[*] Updating system packages..."
sudo apt-get update -y
sudo apt-get install -y docker.io docker-compose git openssl curl

# Start & enable Docker service
sudo systemctl start docker
sudo systemctl enable docker

# 3. Clone Repository (if not already in the directory)
if [ ! -f docker-compose.yaml ] && [ ! -d .git ]; then
    echo "[*] Clones repository directory..."
    git clone https://github.com/Yashu-maheshwari/Calling-ai-agent-.git .
fi

# 4. Generate Brand-New Safe Passwords & Security Keys
echo "[*] Creating secure environment variables (.env)..."
if [ ! -f .env ]; then
    # Generate fresh cryptographically secure passwords
    JWT_SECRET=$(openssl rand -hex 32)
    PG_PASSWORD=$(openssl rand -hex 32)
    REDIS_PASSWORD=$(openssl rand -hex 32)
    MINIO_USER="dograh_admin_$(openssl rand -hex 4)"
    MINIO_PASSWORD=$(openssl rand -hex 32)

    cat <<EOT > .env
OSS_JWT_SECRET=$JWT_SECRET
POSTGRES_PASSWORD=$PG_PASSWORD
REDIS_PASSWORD=$REDIS_PASSWORD
MINIO_ROOT_USER=$MINIO_USER
MINIO_ROOT_PASSWORD=$MINIO_PASSWORD
EOT
    echo "[+] Created new .env file with secure unique passwords."
else
    echo "[*] Existing .env found. Skipping generation."
fi

# 5. Start the Dograh Services Stack
echo "[*] Pulling images and starting Docker containers..."
# Run docker compose in background
sudo docker-compose up -d

echo "[*] Waiting for PostgreSQL database to become healthy..."
until [ "$(sudo docker inspect --format='{{status}}' dograh-postgres-1 2>/dev/null)" == "healthy" ]; do
    sleep 2
done
echo "[+] PostgreSQL database is ONLINE and healthy."

# 6. Restore Database Schema from SQL Backup
if [ -f dograh_db_backup.sql ]; then
    echo "[*] Restoring database schema from dograh_db_backup.sql..."
    sudo docker exec -i dograh-postgres-1 psql -U postgres -d postgres < dograh_db_backup.sql
    echo "[+] Database schema and campaign data restored successfully."
else
    echo "[!] Warning: dograh_db_backup.sql not found. Database restoration skipped."
fi

# 7. Print Completion Details
echo "=========================================================="
echo "    AWS DEPLOYMENT COMPLETED SUCCESSFULLY!                "
echo "=========================================================="
echo "Backend API:    http://localhost:8000"
echo "Web UI:         http://localhost:3010"
echo ""
echo "Next Steps:"
echo "1. Run Cloudflare Tunnel client on AWS to map port 8000 publicly."
echo "2. Copy the mapped tunnel URL."
echo "3. Update DOGRAH_API_ENDPOINT in your Google Sheets Script Properties."
echo "=========================================================="
