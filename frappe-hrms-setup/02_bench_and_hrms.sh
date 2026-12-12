#!/usr/bin/env bash
# Step 2: install the bench tool, create the bench folder, add the hrms app.
# Cast evidence: bench CLI 5.31.1 installed with
#   python3 -m pip install --break-system-packages frappe-bench   (line 424/018)
# Cast command (line 912):
#   bench init --python python3 --frappe-path /workspaces/frappe/frappe-src /workspaces/frappe-bench
# Cast command (line 1039): bench get-app /workspaces/frappe/frappe-src
# Fix from the cast: the cast used Python 3.14 and it failed. This script uses Python 3.12.
# Fix from the cast: hrms must match frappe, so both use version-15 here.
set -euo pipefail
source "$(dirname "$0")/00_config.sh"

echo "=== STEP 2: BENCH TOOL & BENCH FOLDER ==="
if [ "$(id -u)" -eq 0 ]; then
  echo "ERROR: Bench must not run as root. Run as your normal user."
  exit 1
fi

# Python version check: Frappe v15 needs Python 3.10 to 3.12.
PYVER="$("$PYTHON_BIN" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"
case "$PYVER" in
  3.10|3.11|3.12) echo "Python $PYVER OK" ;;
  *) echo "ERROR: Python $PYVER is not supported by Frappe v15. Use Python 3.12."
     echo "Install it first, for example: sudo apt-get install -y python3.12 python3.12-venv python3.12-dev"
     exit 1 ;;
esac

# Install the bench tool if it is missing. --break-system-packages is needed on Ubuntu 24.04.
if ! command -v bench >/dev/null 2>&1; then
  echo "Installing frappe-bench..."
  "$PYTHON_BIN" -m pip install --break-system-packages frappe-bench 2>&1 \
    || python3 -m pip install --break-system-packages frappe-bench 2>&1 \
    || pip3 install --user frappe-bench 2>&1
fi
export PATH="$HOME/.local/bin:$PATH"
bench --version || "$HOME/.local/bin/bench" --version

# Create the bench folder. It clones frappe on the version-15 branch.
if [ -d "$BENCH_DIR/apps/frappe" ]; then
  echo "Bench folder already exists at $BENCH_DIR - skip init."
else
  if [ -e "$BENCH_DIR" ]; then
    echo "ERROR: $BENCH_DIR exists but has no apps/frappe. It may be a failed init from a past run."
    echo "Check it first. If it is safe to remove, run: rm -rf $BENCH_DIR  (then run this script again)"
    exit 1
  fi
  echo "Creating bench at $BENCH_DIR (this takes a few minutes)..."
  bench init "$BENCH_DIR" --frappe-branch "$FRAPPE_BRANCH" --python "$PYTHON_BIN"
fi

cd "$BENCH_DIR"

# Add the hrms app on the matching version-15 branch.
if [ -d apps/hrms ]; then
  echo "hrms app already present - skip get-app."
else
  echo "Adding hrms app (branch $HRMS_BRANCH)..."
  bench get-app --branch "$HRMS_BRANCH" https://github.com/frappe/hrms hrms
fi

bench version
echo "Step 2 done. Bench folder: $BENCH_DIR"
