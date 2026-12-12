#!/usr/bin/env bash
# Step 4: start Frappe. This runs in the foreground.
# Cast evidence: bench start (line 071/072), pid/redis checks, site on port 8000.
# Press Ctrl+C to stop. Keep this terminal open while you use the site.
set -euo pipefail
source "$(dirname "$0")/00_config.sh"

echo "=== STEP 4: START ==="
if [ ! -d "$BENCH_DIR" ]; then
  echo "ERROR: Bench folder not found at $BENCH_DIR. Run 02 and 03 first."
  exit 1
fi
cd "$BENCH_DIR"
echo "Starting bench in $BENCH_DIR ..."
echo "Open http://$SITE_NAME:8000 after the start finishes."
echo "Login: Administrator / \$SITE_ADMIN_PASSWORD (default 'admin')"
echo "Press Ctrl+C to stop."
exec bench start
