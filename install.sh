
#!/usr/bin/env bash
set -Eeuo pipefail

REPO="https://github.com/samyakwagh168-sketch/Pvp-panel.git"
INSTALL_DIR="/opt/athernodes"

if [[ $EUID -ne 0 ]]; then
  echo "Run as root: sudo bash install.sh"
  exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
  echo "This installer currently supports Ubuntu/Debian only."
  exit 1
fi

apt-get update
apt-get install -y curl git ca-certificates

# Install Node.js 20
if ! command -v node >/dev/null 2>&1 || \
   [[ "$(node -p 'Number(process.versions.node.split(".")[0])')" -lt 20 ]]; then
  curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
  apt-get install -y nodejs
fi

# Install Docker if missing
if ! command -v docker >/dev/null 2>&1; then
  apt-get install -y docker.io
fi

systemctl enable --now docker

# Download panel
if [[ -d "$INSTALL_DIR/.git" ]]; then
  git -C "$INSTALL_DIR" pull
else
  git clone "$REPO" "$INSTALL_DIR"
fi

cd "$INSTALL_DIR"

# Install panel dependencies
npm install --omit=dev

# Configure environment files
[[ -f .env ]] || cp .env.example .env
[[ -f agent/.env ]] || cp agent/.env.example agent/.env

echo
echo "Dependencies installed."
echo "IMPORTANT: Configure both .env files before starting."
echo "Read README.md for the required settings and startup steps."
