#!/bin/bash

set -e

echo "Stopping HTTP Headers App..."

docker compose down

echo ""
echo "All containers have been stopped and removed."
