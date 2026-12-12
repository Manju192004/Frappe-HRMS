# Frappe HRMS local setup — from frappe.cast

Source: `~/Downloads/frappe.cast` (asciinema v2, 15 MB, 55495 lines).
The cast is a Codespaces session (`/workspaces/frappe`, `@Manju192004`).
This folder turns the working setup commands in it into small scripts.

## How to run

```bash
cd ~/Downloads/frappe-hrms-setup
./run_all.sh
./04_start.sh        # foreground — Ctrl+C stops it. Keep this terminal open.
# open http://site1.local:8000  →  Administrator / admin
./05_verify.sh       # run in a second terminal while 04_start.sh runs
```

Change passwords (recommended — `admin` / `rootpass` come from the cast):

```bash
DB_ROOT_PASSWORD='my-db-pass' SITE_ADMIN_PASSWORD='my-admin-pass' ./run_all.sh
```

| File | What it does |
|---|---|
| `00_config.sh` | Shared settings. Bench folder `$HOME/frappe-bench`, site `site1.local`, branches, passwords. |
| `01_system_packages.sh` | apt packages (MariaDB, Redis, Supervisor…), MariaDB utf8mb4 config, start services, set root password, check `SELECT VERSION()` + `redis-cli ping`. |
| `02_bench_and_hrms.sh` | Install bench tool, `bench init`, add hrms app, Python check. |
| `03_site_and_install_hrms.sh` | Add `/etc/hosts` entry, `bench new-site site1.local`, `install-app hrms`, `developer_mode`, `bench build`. |
| `04_start.sh` | `bench start` in the foreground. |
| `05_verify.sh` | The cast's own checks: `show-config`, `tabJob%` tables, `list-apps`, HTTP check, hrms version + doctype count. |
| `run_all.sh` | Runs steps 1–3 in order. |

Each step script is safe to run again: it skips work that is already done.

## Cast commands → script steps

| Cast evidence | Script |
|---|---|
| `git clone hrms hrms-src`, `git clone --branch version-15 frappe frappe-src` (lines 1–2) | `02` — bench clones frappe; `bench get-app` adds hrms |
| `python3 -m pip install --break-system-packages frappe-bench`, bench 5.31.1 | `02` |
| `sudo apt-get install … mariadb-server redis-server supervisor python3-dev python3-venv python3-pip libmariadb-dev pkg-config git curl` + `service mariadb/redis-server start` (line 631) | `01` |
| MariaDB 10.11.14, Redis `PONG` after start (lines 884–909) | `01` (check) + `05` |
| `ALTER USER 'root'@'localhost' IDENTIFIED BY 'rootpass'` (line 901) | `01`, password from `$DB_ROOT_PASSWORD` |
| `bench init --python python3 --frappe-path …/frappe-src …/frappe-bench` (line 912) | `02` — see fix 1 below |
| `bench get-app …/frappe-src` (line 1039) | `02` — `bench get-app --branch version-15 …/hrms hrms` |
| Site `site1.local`, `db_type: mariadb`, `developer_mode: 1` (lines 568/578) | `03` (`bench new-site` writes a correct config) |
| `bench start` in background (lines 071–072) | `04_start.sh` (foreground — safer to stop) |
| `bench --site site1.local show-config / mariadb -e "SHOW TABLES LIKE 'tabJob%'"`, curl `get_logged_user` (lines 147/521) | `05_verify.sh` |
| Module 02 checks: hrms `__version__`, `hooks.py` (`website_generators`, `doc_events`, `scheduler_events`), 17 job/interview/offer/onboard doctypes | `05_verify.sh` (version + count) |

## Two fixes you must know (the cast did not finish a working site)

1. **Python 3.14 → 3.12.** The cast ran Python 3.14.2, and `bench init` failed
   there (lines 915–926), plus PyPI timeouts. Frappe v15 needs Python 3.10–3.12.
   `01` installs the system Python 3.12 packages and `02` refuses to continue
   on any other Python version.
2. **Matching branches.** The cast cloned hrms at `557e5b1` (`__version__ = "17.0.0-dev"`,
   needs frappe `>=17.0.0-dev`) together with frappe `version-15`. Those do not match.
   Here both use `version-15`. Change `FRAPPE_BRANCH`/`HRMS_BRANCH` in `00_config.sh`
   together if you want a newer pair.

Other cast failures are also avoided: bench commands run **inside** the bench folder
(the cast ran them outside and got `No such option: --site`), Redis ports come from
`bench init` (the cast hand-made configs and hit `redis://127.0.0.1:11311` refused),
and `new-site`/`install-app` are run properly in `03` (the cast never completed them).

## Requirements

- Ubuntu 24.04 (the cast OS), a normal user account (not root — bench refuses root; scripts use `sudo`).
- Python 3.12, Node/npm, git, curl.
- Internet access for apt/PyPI/GitHub — the cast failed twice on PyPI timeouts, so a stable connection matters.
- ~30–60 minutes first run (apt + bench init + site create + build).

## If something fails

- MariaDB password wrong: `mariadb -u root -p -e "SELECT VERSION();"` (prompts, no echo).
- Partial bench folder: `02` stops with a message. Check, then `rm -rf ~/frappe-bench` and run again.
- Site not opening: `05_verify.sh` shows which check fails; HTTP 403 = site is up, log in.
- `bench get-app` syntax changed in a future bench version: see `bench get-app --help`.
