#!/bin/bash

set -e

echo "Starting HTTP Headers App..."

# Check .env file exists
if [ ! -f .env ]; then
  echo "ERROR: .env file not found."
  echo "Create a .env file with CLOUDFLARE_TUNNEL_TOKEN set. See .env.example for reference."
  exit 1
fi

# Load .env and validate required variables
source .env

if [ -z "$CLOUDFLARE_TUNNEL_TOKEN" ] || [ "$CLOUDFLARE_TUNNEL_TOKEN" = "your_token_here" ]; then
  echo "ERROR: CLOUDFLARE_TUNNEL_TOKEN is not set in your .env file."
  echo "Get your token from: https://one.dash.cloudflare.com -> Networks -> Tunnels"
  exit 1
fi

if [ -z "$APP_PORT" ]; then
  echo "ERROR: APP_PORT is not set in your .env file."
  echo "Add APP_PORT=3000 to your .env file. See .env.example for reference."
  exit 1
fi

# Check SSL certificates exist
if [ ! -f nginx/certs/self-signed.crt ] || [ ! -f nginx/certs/self-signed.key ]; then
  echo "ERROR: SSL certificates not found in nginx/certs/."
  echo "Generate them by running:"
  echo ""
  echo "  docker run --rm -v \$(pwd)/nginx/certs:/certs alpine/openssl req -x509 \\"
  echo "    -nodes -days 365 -newkey rsa:2048 \\"
  echo "    -keyout /certs/self-signed.key \\"
  echo "    -out /certs/self-signed.crt \\"
  echo "    -subj \"/CN=localhost\""
  echo ""
  exit 1
fi

# Build and start containers
docker compose up -d --build

echo ""
echo "Containers are up and running."
echo "  Direct (Node):  http://localhost:${APP_PORT}"
echo "  Via Nginx HTTP: http://localhost  (redirects to HTTPS)"
echo "  Via Nginx HTTPS: https://localhost  (self-signed cert — accept browser warning)"
echo "  Tunnel: Check your Cloudflare dashboard for the public URL."
