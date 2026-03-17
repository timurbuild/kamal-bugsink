set dotenv-load
set dotenv-filename := ".kamal/secrets"

# Initialize .kamal/secrets with auto-generated cryptographic values
init:
    #!/usr/bin/env bash
    set -euo pipefail
    if [ -f .kamal/secrets ]; then
        echo "Error: .kamal/secrets already exists. Remove it first to reinitialize."
        exit 1
    fi
    cp .kamal/secrets.example .kamal/secrets
    SECRET_KEY=$(openssl rand -base64 50 | tr -d '\n')
    POSTGRES_PASSWORD=$(openssl rand -base64 32 | tr -d '/+=' | head -c 32)
    sed -i '' "s|^SECRET_KEY=.*|SECRET_KEY=${SECRET_KEY}|" .kamal/secrets
    sed -i '' "s|^POSTGRES_PASSWORD=.*|POSTGRES_PASSWORD=${POSTGRES_PASSWORD}|" .kamal/secrets
    echo "Created .kamal/secrets with generated cryptographic values."
    echo ""
    echo "Now edit .kamal/secrets to set:"
    echo "  SERVER_IP                - your server's IP address"
    echo "  BUGSINK_HOST             - domain name (e.g. bugsink.example.com)"
    echo "  REGISTRY_USERNAME        - Docker registry username"
    echo "  KAMAL_REGISTRY_PASSWORD  - Docker registry password or access token"
    echo "  CREATE_SUPERUSER         - admin email:password for first boot"

# First-time server setup: provisions Docker, boots proxy + database, deploys app
setup:
    kamal setup

# Deploy or update Bugsink
deploy:
    kamal deploy

# Follow application logs
logs:
    kamal app logs -f

# Follow PostgreSQL logs
logs-db:
    kamal accessory logs db -f

# Reboot database (e.g. after config changes)
reboot-db:
    kamal accessory reboot db
