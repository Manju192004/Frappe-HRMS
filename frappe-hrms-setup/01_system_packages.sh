#!/usr/bin/env bash
# Step 1 from the cast: install system packages, start MariaDB and Redis.
# Cast command (line 631): sudo apt-get install -y --no-install-recommends
#   mariadb-server redis-server supervisor python3-dev python3-venv python3-pip
#   libmariadb-dev pkg-config git curl
# Cast command (line 901): set MariaDB root password to 'rootpass', then
#   mariadb -u root -prootpass -e "SELECT VERSION();" and redis-cli ping.
set -euo pipefail
source "$(dirname "$0")/00_config.sh"

echo "=== STEP 1: SYSTEM SERVICES & PACKAGES ==="
echo "Python: $PYTHON_BIN ($("$PYTHON_BIN" --version 2>&1))"
if [ "$(id -u)" -eq 0 ]; then
  echo "ERROR: Run this script as your normal user, not as root. Bench refuses to run as root."
  echo "sudo will ask for your password in the next steps."
  exit 1
fi

sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  mariadb-server redis-server supervisor \
  python3-dev python3-venv python3-pip libmariadb-dev pkg-config \
  git curl build-essential libffi-dev libssl-dev libjpeg-dev libpng-dev

# MariaDB settings that Frappe needs (utf8mb4). Safe to run again.
sudo tee /etc/mysql/mariadb.conf.d/99-frappe.cnf >/dev/null <<'EOF'
[mysqld]
character-set-client-handshake = FALSE
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci
EOF

# Start the services. Works with systemd and with the older service command.
sudo service mariadb start 2>/dev/null || sudo systemctl start mariadb 2>/dev/null || true
sudo service redis-server start 2>/dev/null || sudo systemctl start redis-server 2>/dev/null || true
sudo service supervisor start 2>/dev/null || sudo systemctl start supervisor 2>/dev/null || true

# Set the MariaDB root password only if the password login does not work yet.
if ! mariadb -u root -p"$DB_ROOT_PASSWORD" -e "SELECT 1" >/dev/null 2>&1; then
  echo "Setting MariaDB root password (default 'rootpass' from the cast; override with DB_ROOT_PASSWORD)..."
  sudo mariadb -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '$DB_ROOT_PASSWORD'; FLUSH PRIVILEGES;"
fi

for i in 1 2 3 4 5 6 7 8 9 10; do
  if mariadb -u root -p"$DB_ROOT_PASSWORD" -e "SELECT VERSION();" && redis-cli ping; then
    break
  fi
  echo "Waiting for MariaDB/Redis... ($i/10)"
  sleep 2
done

mariadb -u root -p"$DB_ROOT_PASSWORD" -e "SELECT VERSION();"
redis-cli ping

# Node and Yarn are needed by bench. Install Yarn only if it is missing.
echo "Node: $(node --version 2>&1)  npm: $(npm --version 2>&1)"
if ! command -v yarn >/dev/null 2>&1; then
  echo "Installing yarn..."
  sudo npm install -g yarn || echo "WARN: yarn install failed. Run: sudo npm install -g yarn"
fi

echo "Step 1 done."
