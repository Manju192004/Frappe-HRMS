#!/usr/bin/env bash
# Run steps 1 to 3. Step 4 (bench start) runs in the foreground, so run it after this script.
set -euo pipefail
cd "$(dirname "$0")"

echo "=== FRAPPE HRMS LOCAL SETUP ==="
echo "Bench folder: $HOME/frappe-bench  Site: site1.local"
echo "Sample with your own passwords:"
echo "  DB_ROOT_PASSWORD='my-db-pass' SITE_ADMIN_PASSWORD='my-admin-pass' ./run_all.sh"
echo

./01_system_packages.sh
./02_bench_and_hrms.sh
./03_site_and_install_hrms.sh

echo
echo "Setup steps 1-3 done."
echo "Next: ./04_start.sh   (keep that terminal open, Ctrl+C stops it)"
echo "Then open http://site1.local:8000  Login: Administrator / admin (or your SITE_ADMIN_PASSWORD)"
echo "Check in a second terminal: ./05_verify.sh"
