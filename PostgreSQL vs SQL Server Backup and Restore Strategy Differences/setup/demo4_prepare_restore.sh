#!/usr/bin/env bash
# =====================================================================
# Demo 4, step 6: stage the recovery in the EMPTY data directory of the
# "pgrestore" container. PostgreSQL is NOT running while this executes.
#
# Follows PostgreSQL documentation section 25.3.5:
#   - restore the base backup into the data directory
#   - remove the WAL files that came with the backup
#   - write the recovery settings
#   - create recovery.signal
#
# Usage:   demo4_prepare_restore.sh [time|name]
#   time   recover to the timestamp in /backups/pitr_target_time.txt (default)
#   name   recover to the named restore point "before_cleanup" (fallback)
#
# Execution context: [DOCKER CONTAINER SHELL] in a one-off "pgrestore"
# container (Linux, Bash), as the Linux user "postgres".
# Start it from [WINDOWS POWERSHELL] in the demo folder (example C:\PgDemo) with:
#   docker compose run --rm --no-deps --user postgres --entrypoint bash pgrestore /demo/demo4_prepare_restore.sh time
# =====================================================================
set -euo pipefail

mode="${1:-time}"
pgdata="${PGDATA:-/var/lib/postgresql/18/docker}"
backup=/backups/base1
target_file=/backups/pitr_target_time.txt

fail() { echo "ERROR: $*" >&2; exit 1; }

[ -f "$backup/backup_label" ] || fail "no base backup at $backup (run Demo 2 first)"
[ ! -e "$pgdata/PG_VERSION" ] || fail "$pgdata already holds a cluster. Reset the restore target first (see Part 10 of START_HERE.md)."

case "$mode" in
  time) [ -s "$target_file" ] || fail "$target_file missing (run demo4_mark_good_point.sh first)"
        target_line="recovery_target_time = '$(cat "$target_file")'" ;;
  name) target_line="recovery_target_name = 'before_cleanup'" ;;
  *)    fail "usage: demo4_prepare_restore.sh [time|name]" ;;
esac

echo "1/4 Restoring base backup $backup -> $pgdata"
mkdir -p "$pgdata"
chmod 700 "$pgdata"
cp -a "$backup/." "$pgdata/"

echo "2/4 Removing WAL files that came with the backup (archive will supply WAL)"
find "$pgdata/pg_wal" -maxdepth 1 -type f -delete

echo "3/4 Writing recovery settings to postgresql.conf"
cat >> "$pgdata/postgresql.conf" <<EOF

# --- Demo 4 recovery settings (added by demo4_prepare_restore.sh) ---
restore_command = 'cp /walarchive/%f %p'
$target_line
recovery_target_action = 'promote'
EOF
tail -n 4 "$pgdata/postgresql.conf"

echo "4/4 Creating recovery.signal"
touch "$pgdata/recovery.signal"
ls -l "$pgdata/recovery.signal"

echo
echo "Staged. Start recovery from [WINDOWS POWERSHELL] with:"
echo "  docker compose --profile restore up -d pgrestore"
