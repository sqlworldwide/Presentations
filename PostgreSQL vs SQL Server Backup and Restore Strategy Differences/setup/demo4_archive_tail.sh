#!/usr/bin/env bash
# =====================================================================
# Demo 4, step 5: the PostgreSQL answer to a tail-log backup.
# Close the current WAL segment and wait until it is in the archive.
# Recovery cannot reach the target unless WAL past the target is archived.
#
# Execution context: [DOCKER CONTAINER SHELL] inside "pgdemo" (Linux, Bash).
# Start it from [WINDOWS POWERSHELL] with:
#   docker exec -u postgres pgdemo bash /demo/demo4_archive_tail.sh
# =====================================================================
set -euo pipefail

seg=$(psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -Atc "SELECT pg_walfile_name(pg_current_wal_lsn());")
echo "Current WAL segment  : $seg"

psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -Atc "SELECT pg_switch_wal();" > /dev/null
echo "Requested a WAL switch. Waiting for the archiver..."

for i in $(seq 1 30); do
  if [ -f "/walarchive/$seg" ]; then
    echo "ARCHIVED             : /walarchive/$seg (after ${i}s)"
    exit 0
  fi
  sleep 1
done

echo "NOT ARCHIVED after 30s: $seg"
echo "Check: SELECT failed_count, last_failed_wal FROM pg_stat_archiver;"
exit 1
