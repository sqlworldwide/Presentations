#!/usr/bin/env bash
# =====================================================================
# Demo 4, OPTIONAL last step: bring only the orders back to the primary.
# Physical recovery is cluster-wide, so the practical fix for "one table
# in one database" is: recover the cluster elsewhere, then copy the data
# across with the logical tools.
#
# Execution context: [DOCKER CONTAINER SHELL] inside "pgrestore" (Linux, Bash).
# Start it from [WINDOWS POWERSHELL] with:
#   docker exec -e PGPASSWORD=DemoOnly-NotForProd-2026 pgrestore bash /demo/demo4_copy_orders_back.sh
# The password is DEMO ONLY - DO NOT USE IN PRODUCTION.
# =====================================================================
set -euo pipefail

echo "Rows in primary before: $(psql -X -h pgdemo -U postgres -d salesdb -Atc 'SELECT count(*) FROM orders;')"

pg_dump -U postgres -h /var/run/postgresql -d salesdb -t orders --data-only \
  | psql -X -v ON_ERROR_STOP=1 -h pgdemo -U postgres -d salesdb > /dev/null

echo "Rows in primary after : $(psql -X -h pgdemo -U postgres -d salesdb -Atc 'SELECT count(*) FROM orders;')"
