#!/usr/bin/env bash
# =====================================================================
# Preflight check for the demo environment.
# Execution context: [DOCKER CONTAINER SHELL] inside "pgdemo" (Linux, Bash).
# Start it from [WINDOWS POWERSHELL] with:
#   docker exec -u postgres pgdemo bash /demo/preflight.sh
# Prints PASS / FAIL per check. Exit code 0 only if everything passed.
# =====================================================================
set -u
fails=0
q() { psql -X -U postgres -d "${2:-postgres}" -Atc "$1" 2>&1; }
check() {  # check "label" "actual" "expected"
  if [ "$2" = "$3" ]; then echo "PASS  $1 = $2"; else echo "FAIL  $1 = '$2' (expected '$3')"; fails=$((fails+1)); fi
}

echo "--- server"
ver=$(q "SHOW server_version;")
case "$ver" in 18.*) echo "PASS  server_version = $ver";; *) echo "FAIL  server_version = '$ver' (expected 18.x)"; fails=$((fails+1));; esac
check "data_directory" "$(q "SHOW data_directory;")" "/var/lib/postgresql/18/docker"
check "wal_level"      "$(q "SHOW wal_level;")"      "replica"
check "archive_mode"   "$(q "SHOW archive_mode;")"   "on"
check "archive_command" "$(q "SHOW archive_command;")" "test ! -f /walarchive/%f && cp %p /walarchive/%f"

echo "--- databases"
check "salesdb exists" "$(q "SELECT count(*) FROM pg_database WHERE datname='salesdb';")" "1"
check "hrdb exists"    "$(q "SELECT count(*) FROM pg_database WHERE datname='hrdb';")"    "1"
check "salesdb.orders rows"    "$(q "SELECT count(*) FROM orders;" salesdb)"    "1000"
check "salesdb.customers rows" "$(q "SELECT count(*) FROM customers;" salesdb)" "50"
check "hrdb.employees rows"    "$(q "SELECT count(*) FROM employees;" hrdb)"    "10"
check "hrdb.activity_log rows" "$(q "SELECT count(*) FROM activity_log;" hrdb)" "0"

echo "--- folders"
for d in /walarchive /backups; do
  if [ -d "$d" ] && [ -w "$d" ]; then echo "PASS  $d is writable by $(id -un)"; else echo "FAIL  $d is not writable by $(id -un)"; fails=$((fails+1)); fi
done
if [ -e /backups/base1 ]; then echo "FAIL  /backups/base1 already exists (Demo 2 needs it absent)"; fails=$((fails+1)); else echo "PASS  /backups/base1 absent"; fi

echo "--- archiving"
check "archiver failed_count" "$(q "SELECT failed_count FROM pg_stat_archiver;")" "0"
echo "INFO  files in /walarchive: $(ls -1 /walarchive 2>/dev/null | wc -l)"

echo "--- replication connection (needed by pg_basebackup)"
if psql -X -U postgres "dbname=replication replication=true" -Atc "IDENTIFY_SYSTEM;" >/dev/null 2>&1; then
  echo "PASS  local replication connection works"
else
  echo "WARN  local replication connection test did not succeed (not counted; Demo 2 is the real test)"
fi

echo
if [ "$fails" -eq 0 ]; then echo "PREFLIGHT: ALL CHECKS PASSED"; else echo "PREFLIGHT: $fails CHECK(S) FAILED"; fi
exit "$fails"
