#!/usr/bin/env bash
# Step 3: create the site (site1.local from the cast), install hrms, build assets.
# Cast evidence: site name site1.local, db_type mariadb, db_name site1_local,
#   developer_mode 1 (lines 568/578). The cast never ran new-site/install-app
#   to completion (bench run outside a bench folder, redis port mismatch,
#   and Python 3.14 / network failures). This script is the correct form:
#   bench commands run INSIDE the bench folder.
set -euo pipefail
source "$(dirname "$0")/00_config.sh"

echo "=== STEP 3: SITE & INSTALL HRMS ==="
if [ ! -d "$BENCH_DIR/apps/hrms" ]; then
  echo "ERROR: hrms app not found in $BENCH_DIR/apps/hrms. Run 02_bench_and_hrms.sh first."
  exit 1
fi
cd "$BENCH_DIR"

# Let this computer resolve site1.local to 127.0.0.1 so the browser can open it.
if ! grep -q " $SITE_NAME\$" /etc/hosts 2>/dev/null; then
  echo "Adding 127.0.0.1 $SITE_NAME to /etc/hosts (sudo)..."
  echo "127.0.0.1 $SITE_NAME" | sudo tee -a /etc/hosts >/dev/null
fi

# Create the site. Admin password default is 'admin' - override with SITE_ADMIN_PASSWORD.
# --no-mariadb-socket makes bench use password login, which matches the root password above.
if [ -d "sites/$SITE_NAME" ] && [ -f "sites/$SITE_NAME/site_config.json" ]; then
  echo "Site $SITE_NAME already exists - skip new-site."
else
  echo "Creating site $SITE_NAME..."
  bench new-site "$SITE_NAME" \
    --mariadb-root-username root \
    --mariadb-root-password "$DB_ROOT_PASSWORD" \
    --admin-password "$SITE_ADMIN_PASSWORD" \
    --no-mariadb-socket
fi

# Install the hrms app on the site if it is not installed yet.
if bench --site "$SITE_NAME" list-apps 2>/dev/null | grep -qx "hrms"; then
  echo "hrms already installed on $SITE_NAME - skip install-app."
else
  echo "Installing hrms on $SITE_NAME..."
  bench --site "$SITE_NAME" install-app hrms
fi

bench --site "$SITE_NAME" set-config developer_mode 1 || true

echo "Building assets (this can take a few minutes)..."
bench build --app hrms 2>&1 || bench build 2>&1 || true

echo "Step 3 done."
echo "Next: run ./04_start.sh in this terminal, then open http://$SITE_NAME:8000"
echo "Login: Administrator / \$SITE_ADMIN_PASSWORD (default 'admin')"
