#!/usr/bin/env bash
# Step 5: check the setup. Run this in a SECOND terminal while 04_start.sh is running.
# Cast checks used: bench --site site1.local show-config (lines 521/568),
#   bench --site site1.local mariadb -e "SHOW TABLES LIKE 'tabJob%';" (line 147),
#   curl http://site1.local/api/method/frappe.auth.get_logged_user (lines 521/542),
#   supervisorctl status, redis-cli ping, grep __version__ in hrms/__init__.py (line 4),
#   ls hrms/hr/doctype | grep -cE "job|interview|offer|onboard" (line 7, cast result: 17).
set -uo pipefail
source "$(dirname "$0")/00_config.sh"

echo "=== VERIFY ==="
echo "--- 1. Python / bench ---"
"$PYTHON_BIN" --version 2>&1 || true
command -v bench >/dev/null 2>&1 && bench --version 2>&1 || "$HOME/.local/bin/bench" --version 2>&1 || echo "bench: not found"

echo "--- 2. MariaDB / Redis ---"
mariadb -u root -p"$DB_ROOT_PASSWORD" -e "SELECT VERSION();" 2>&1 || echo "MariaDB: not running or password wrong"
redis-cli ping 2>&1 || echo "Redis: not running"

if [ -d "$BENCH_DIR" ]; then
  cd "$BENCH_DIR"
  echo "--- 3. Site config ---"
  bench --site "$SITE_NAME" show-config 2>&1 | head -n 20 || true
  echo "--- 4. hrms tables (tabJob%) ---"
  bench --site "$SITE_NAME" mariadb -e "SHOW TABLES LIKE 'tabJob%';" 2>&1 || true
  echo "--- 5. Installed apps ---"
  bench --site "$SITE_NAME" list-apps 2>&1 || true
  echo "--- 6. HTTP check (403 or 401 means the site is up, login is required) ---"
  curl -s -o /dev/null -w "HTTP %{http_code}\n" --max-time 5 "http://$SITE_NAME:8000/api/method/frappe.auth.get_logged_user" 2>&1 || echo "HTTP: unreachable - is 04_start.sh running?"
  echo "--- 7. hrms version and doctypes ---"
  grep -n "__version__" apps/hrms/hrms/__init__.py 2>&1 || true
  ls apps/hrms/hrms/hr/doctype 2>/dev/null | grep -cE "job|interview|offer|onboard" || true
else
  echo "--- Bench folder not found at $BENCH_DIR - run 02 and 03 first. ---"
fi
echo "Verify done."
