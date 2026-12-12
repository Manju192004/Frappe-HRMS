#!/usr/bin/env bash
# Shared settings for the Frappe HRMS local setup scripts.
# Override any value like this before you run a script:
#   DB_ROOT_PASSWORD='my-password' ./run_all.sh
# Source code: frappe.cast in /home/balambika/Downloads/frappe.cast (15 MB, 55495 lines, v2).
# Cast evidence: hrms @ 557e5b1 initially, bench 5.31.1, site1.local, MariaDB 10.11, redis.
# Two fixes from the cast are applied here (see README.md):
#   1. Python 3.12 (not 3.14 from the cast - v15 does not support 3.14).
#   2. frappe and hrms both on version-15 (cast mixed hrms dev/17 with frappe version-15).

BENCH_DIR="${BENCH_DIR:-$HOME/frappe-bench}"
SITE_NAME="${SITE_NAME:-site1.local}"
SITE_ADMIN_PASSWORD="${SITE_ADMIN_PASSWORD:-admin}"
# Default is 'rootpass' from the cast. Change it for any real use.
DB_ROOT_PASSWORD="${DB_ROOT_PASSWORD:-rootpass}"
FRAPPE_BRANCH="${FRAPPE_BRANCH:-version-15}"
HRMS_BRANCH="${HRMS_BRANCH:-version-15}"
PYTHON_BIN="${PYTHON_BIN:-$(command -v python3.12 || command -v python3)}"

export PATH="$HOME/.local/bin:$PATH"
