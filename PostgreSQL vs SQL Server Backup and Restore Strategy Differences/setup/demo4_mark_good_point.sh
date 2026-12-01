#!/usr/bin/env bash
# =====================================================================
# Demo 4, step 3: record the "last known good" moment, two ways.
#   1. A timestamp, saved to /backups/pitr_target_time.txt
#   2. A named restore point called "before_cleanup" (the fallback route)
# Then wait 3 seconds so the mistake that follows is clearly later.
#
# Execution context: [DOCKER CONTAINER SHELL] inside "pgdemo" (Linux, Bash).
# Start it from [WINDOWS POWERSHELL] with:
#   docker exec -u postgres pgdemo bash /demo/demo4_mark_good_point.sh
# =====================================================================
set -euo pipefail

target_file=/backups/pitr_target_time.txt

# clock_timestamp() prints with a numeric UTC offset (for example +00).
# recovery_target_time does not accept time zone abbreviations such as EST.
psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -Atc "SELECT clock_timestamp();" > "$target_file"
psql -X -v ON_ERROR_STOP=1 -U postgres -d postgres -Atc "SELECT pg_create_restore_point('before_cleanup');" > /dev/null

sleep 3

echo "Last known good time : $(cat "$target_file")"
echo "Named restore point  : before_cleanup"
echo "Saved to             : $target_file"
