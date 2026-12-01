# PostgreSQL Backup and Restore Demos: Start Here

**Session:** PostgreSQL vs. SQL Server: Backup and Restore Strategy Differences

- Written by Taiob Ali with assistance from GitHub Copilot
- Email: taiob@sqlworldwide.com
- Bluesky: https://bsky.app/profile/sqlworldwide.bsky.social
- Blog: https://sqlworldwide.com/
- LinkedIn: https://www.linkedin.com/in/sqlworldwide/

**Last modified:** November 30, 2026

## Contents

- [Part 1. Before you start](#part-1-before-you-start)
- [Part 2. Check the computer](#part-2-check-the-computer)
- [Part 3. Install the software](#part-3-install-the-software)
- [Part 4. Copy this folder to the computer](#part-4-copy-this-folder-to-the-computer)
- [Part 5. Build the environment](#part-5-build-the-environment)
- [Part 6. Connect pgAdmin](#part-6-connect-pgadmin)
- [Part 7. Demo 1: Logical Backup and Restore (pg_dump and pg_restore)](#part-7-demo-1-logical-backup-and-restore-pg_dump-and-pg_restore)
- [Part 8. Demo 2: Physical Base Backup (pg_basebackup)](#part-8-demo-2-physical-base-backup-pg_basebackup)
- [Part 9. Demo 3: WAL Archiving](#part-9-demo-3-wal-archiving)
- [Part 10. Demo 4: Point-in-Time Recovery](#part-10-demo-4-point-in-time-recovery)
- [Part 11. Run it all again](#part-11-run-it-all-again)
- [Part 12. Remove everything when you are finished](#part-12-remove-everything-when-you-are-finished)
- [Part 13. If something goes wrong during setup](#part-13-if-something-goes-wrong-during-setup)
- [Part 14. Reference](#part-14-reference)
- [Part 15. For the presenter](#part-15-for-the-presenter)

This is the only document you need. Read it from top to bottom and do each step in order. It assumes a computer that has never run these demos. If the software is already installed, Part 3 tells you how to check and skip ahead.

Everything here is **DEMO ONLY - DO NOT USE IN PRODUCTION**. The password in these files is a throwaway.

## Part 1. Before you start

**What is in this folder**

| Item | What it is |
|---|---|
| `START_HERE.md` | This guide: setup, the four demos, reset, cleanup, troubleshooting |
| `docker-compose.yml` | The environment: the PostgreSQL server, the recovery server, their storage |
| `setup` folder | The scripts the demos run. Do not edit them |

**What you will end up with**

- One PostgreSQL 18.7 server in a Docker container, with two small databases (`salesdb`, `hrdb`) and WAL archiving switched on.
- A second container, started only in Demo 4, that is recovered to a point in time.
- Four demos, run in order as one chain: logical backup, base backup, a look at WAL archiving at work, point-in-time recovery. Archiving is switched on when the server starts in Part 5, before any backup is taken. About 33 minutes of commands in total.

**How to read this guide**

- Every command is typed in PowerShell. Most of them run a program inside the Linux container, so paths such as `/backups` are container paths, not Windows paths.
- Run one command at a time. Pasting two lines together makes them run into one another.
- Each command has a short line above it saying what it does, and an "Expected" line below it.
- Lines beginning "Comment:" (or a list under "Comments:") are what the step shows and how it compares with SQL Server.
- `C:\PgDemo` is only an example of a short local folder. Any short local path without spaces works.

**Version.** PostgreSQL 19 was released on November 19, 2026. These demos stay on PostgreSQL 18.7. The image lines in `docker-compose.yml` name the exact image by its digest. Do not edit them.

## Part 2. Check the computer

Source: the Docker Desktop installation page, read on 18 November 2026. Check that page for current requirements.

| Requirement | Detail |
|---|---|
| Windows | Windows 10 64-bit version 22H2, or Windows 11 64-bit version 23H2 or higher. Windows Server is not supported by Docker Desktop. |
| Processor | 64-bit with Second Level Address Translation (SLAT) |
| Memory | 8 GB RAM |
| Firmware setting | Hardware virtualization enabled in BIOS/UEFI |
| Disk | A few gigabytes free. (Estimate; not measured.) |
| Internet | Needed to download the software and, once, the PostgreSQL image. Not needed to run the demos afterwards. |
| Rights | Turning on WSL 2 for the first time needs administrator rights, once per computer. |

To see your Windows version: press Windows+R, type `winver`, press Enter.

## Part 3. Install the software

Three things are needed that do not come with a standard Windows installation.

| # | Software | Why | Where to get it |
|---|---|---|---|
| 1 | WSL 2 | Docker Desktop uses it to run Linux containers | https://learn.microsoft.com/en-us/windows/wsl/install |
| 2 | Docker Desktop for Windows | Runs the PostgreSQL containers | https://docs.docker.com/desktop/setup/install/windows-install/ |
| 3 | pgAdmin 4 | Graphical tool used to look at the databases | https://www.pgadmin.org/download/pgadmin-4-windows/ |

You do not install PostgreSQL on Windows. It runs inside the container, and so do psql, pg_dump and the other client programs.

**Docker Desktop licence, in Docker's own summary:** free for personal use, education, non-commercial open source projects and small businesses (fewer than 250 employees and less than $10 million in annual revenue). Otherwise professional use requires a paid subscription. On a work computer, check with your employer first.

**Already installed? Check and skip.** Start Docker Desktop, then run the two checks under 3.2. If the first prints `linux` and the second prints a version, and pgAdmin 4 opens, go straight to Part 4.

### 3.1 WSL 2

Open PowerShell as administrator (right-click, "Run as administrator").

Checks whether a current WSL is already installed. If it prints version details, go to 3.2:

```powershell
wsl --version
```
Turns on the Windows features WSL needs and installs it. Restart the computer afterwards:

```powershell
wsl --install
```
Only if WSL was already there but old. Brings it up to date:

```powershell
wsl --update
```
### 3.2 Docker Desktop

1. Download the installer from the Docker page in the table above and run it.
2. Choose the WSL 2 backend when asked (it is the default).
3. Start Docker Desktop from the Start menu and accept the agreement. It does not start by itself after installation.
4. Wait until it reports that the engine is running.

Then, in an ordinary PowerShell window (not administrator):

Confirms Docker is running and using Linux containers. It must print `linux`. An error means Docker Desktop is not running yet:

```powershell
docker version --format "{{.Server.Os}}"
```
Prints the Compose version, which confirms the `docker compose` command is available:

```powershell
docker compose version
```
### 3.3 pgAdmin 4

Download the Windows installer from the pgAdmin page in the table above and run it. Start pgAdmin once to confirm it opens.

### What the demos were tested with

| Item | Version in the test run (18 November 2026) |
|---|---|
| Docker Engine | 29.9.3 |
| Docker Compose | v5.7.0 |
| PostgreSQL image | `postgres:18.7`, pinned by digest in `docker-compose.yml` |
| pgAdmin 4 | 9.19 (desktop mode) |
| Windows | Windows 11 |
| Shell | PowerShell 7.6.10, in the Visual Studio Code terminal |

Newer versions should work, but only these were tested. Windows PowerShell 5.1, which ships with Windows, is expected to work but has not been tested.

## Part 4. Copy this folder to the computer

Put this whole folder in a short local folder, for example `C:\PgDemo`. Do not run the demos from inside a cloud-synced folder such as OneDrive, or from a path with spaces.

Copies the folder and everything under it. Replace `<path to this folder>` with wherever this folder is now (a synced cloud folder, a USB stick, an unzipped download):

```powershell
robocopy "<path to this folder>" C:\PgDemo /E
```
**Line endings warning.** The files in `setup` that end in `.sh` run inside Linux and must keep Unix (LF) line endings. Do not open and save them in Notepad. If the files reach the computer through Git, set `core.autocrlf` to `false` or `input` first. The symptom of broken line endings is an error containing `$'\r': command not found`.

## Part 5. Build the environment

All commands are typed in PowerShell. Docker Desktop must be running.

**Step 5.1. Go to the demo folder.**

Makes the demo folder the current folder. Every `docker compose` command must be run from here, because it looks for `docker-compose.yml` in the current folder:

```powershell
cd C:\PgDemo
```
**Step 5.2. Check the two ports.**

Lists any program listening on the two ports the demos need. No output means both are free:

```powershell
Get-NetTCPConnection -LocalPort 54318,54319 -State Listen -ErrorAction SilentlyContinue
```
If a port is in use, edit `docker-compose.yml` and change only the left-hand number in `"54318:5432"` or `"54319:5432"`, then use your number in pgAdmin.

**Step 5.3. Remove anything left from an earlier run.**

Stops and removes both demo servers and deletes their data, the WAL archive and the backups. On a computer that has never run the demos there is nothing to remove, and messages saying something was not found are fine:

```powershell
docker compose --profile restore down -v
```
**Step 5.4. Start the server.**

Creates the storage volumes, runs a small helper that sets folder permissions, and starts the PostgreSQL container named `pgdemo`. The first time on a computer it also downloads the PostgreSQL 18.7 image, which needs internet and can take a few minutes. On this first start the container creates the two demo databases:

```powershell
docker compose up -d
```
**Step 5.5. Wait until it is ready.**

Checks every 2 seconds until PostgreSQL reports healthy. It prints nothing and returns by itself, usually within half a minute. If it has not returned after two minutes, press Ctrl+C and see Part 13:

```powershell
while ((docker inspect -f "{{.State.Health.Status}}" pgdemo) -ne "healthy") { Start-Sleep 2 }
```
**Step 5.6. Look at the containers.**

Lists the containers and their state:

```powershell
docker compose ps -a
```
Expected: `pgdemo` is running and healthy; `pgdemo-volume-init` has exited with code 0; `pgrestore` is not listed.

**Step 5.7. Run the preflight.**

Runs a read-only check script inside the container: version, databases, row counts, archiving settings, folder permissions. It changes nothing:

```powershell
docker exec -u postgres pgdemo bash /demo/preflight.sh
```
Expected last line: `PREFLIGHT: ALL CHECKS PASSED`. Do not start the demos until you see it.

## Part 6. Connect pgAdmin

In pgAdmin: right-click Servers, choose Register, then Server.

| Tab | Field | Value |
|---|---|---|
| General | Name | Demo PRIMARY (pgdemo) |
| Connection | Host name/address | localhost |
| Connection | Port | 54318 |
| Connection | Maintenance database | postgres |
| Connection | Username | postgres |
| Connection | Password | DemoOnly-NotForProd-2026 |

Tick "Save password". You should see `salesdb` and `hrdb` under Databases.

- If the connection fails, read the last line of the error. Lines mentioning GSSAPI are harmless noise; `password authentication failed` means the password was mistyped.
- If an old "Demo RESTORED (pgrestore)" entry is left from an earlier run, remove it now. You register it again during Demo 4, once that server exists. An entry made before the server exists does not connect later.
- pgAdmin does not refresh its tree by itself. After Demo 1, right-click Databases and choose Refresh to see `salesdb_copy`.

---

**The four demos are a chain.** Run Parts 7, 8, 9 and 10 in order, with no reset in between. Demo 4 needs the base backup from Demo 2 and the changes from Demo 3.

**In the session** they run in two blocks. Demos 1 and 2 run together at the "Demo 1 and 2" slide. Demos 3 and 4 run together at the "Demo 3 and 4" slide.

---

## Part 7. Demo 1: Logical Backup and Restore (pg_dump and pg_restore)

Every command is typed in **[WINDOWS POWERSHELL]** from the demo folder. Each one runs a PostgreSQL program **inside the Linux container** `pgdemo`, so paths such as `/backups` are container paths, not Windows paths. Run the steps in the order they are numbered, one command at a time.

### Takeaway

`pg_dump` produces a logical export of one database as it stood at one moment. The file holds the instructions and data needed to rebuild that database: table definitions, rows, index definitions, constraints. It does not hold data pages, it does not hold the cluster's logins, and nothing can be applied on top of it afterwards. Restoring it means creating a database and rebuilding everything inside it. That makes it excellent for copies, migrations and pulling back a single table, and unsuitable as the base for point-in-time recovery.

### Lead-in

Comment: This is the backup most people take first. The interesting part is what is actually in the file.

### Steps

**Step 1. Look at the server in pgAdmin.**

Expand "Demo PRIMARY (pgdemo)". Under Databases there are `salesdb` and `hrdb`. Login/Group Roles sits at server level, outside both databases.

Comment: One server, several databases, shared logins. So far it looks like a SQL Server instance.

**Step 2a. Dump one database.**

Runs `pg_dump` against `salesdb`. `-Fc` chooses the custom format, which is compressed and can be restored selectively. `-f` names the output file inside the container.

```powershell
docker exec -u postgres pgdemo pg_dump -Fc -d salesdb -f /backups/salesdb.dump
```

Expected: no output.

Comment: There is no BACKUP statement. `pg_dump` is a client program. It connects like any other session and reads the database in one consistent snapshot, without blocking the people using it.

**Step 2b. Look at the file it wrote.**

Lists the backups folder with file sizes.

```powershell
docker exec -u postgres pgdemo ls -lh /backups
```

Expected: one file, `salesdb.dump`, about 12K.

**Step 3. Read the dump's table of contents.**

`pg_restore --list` prints what the dump contains without restoring anything.

```powershell
docker exec -u postgres pgdemo pg_restore --list /backups/salesdb.dump
```

Expected: entries of type TABLE, TABLE DATA, SEQUENCE, CONSTRAINT, INDEX and FK CONSTRAINT for `customers` and `orders`.

Comment: This is a list of objects, not pages. The index entries are definitions only, so a restore rebuilds every index. Optimizer statistics are a separate matter, and they are not in this list: pg_dump leaves them out by default. PostgreSQL 18 can include them with `--statistics`. Without that option, run ANALYZE after the restore.

**Step 4. Show that a dump is SQL.**

Runs `pg_dump` again for just the `orders` table, definition only, in plain format. With no `-f`, the result is printed to the screen and no file is written.

```powershell
docker exec -u postgres pgdemo pg_dump -d salesdb -t orders --schema-only
```

Expected: `CREATE TABLE public.orders (...)`, followed by the identity column definition, the primary key and the index, as ordinary SQL.

Comment: The same tool can dump one table or one schema. That selectivity is something a physical backup cannot offer.

**Step 5. Show what a database dump leaves out.**

`pg_dumpall --globals-only` prints the cluster-level objects: roles and tablespaces. Nothing is written to a file.

```powershell
docker exec -u postgres pgdemo pg_dumpall --globals-only
```

Expected: `CREATE ROLE` and `ALTER ROLE` statements.

Comment: Logins belong to the cluster, not to a database, so a `pg_dump` of `salesdb` does not carry them. They have to be dumped separately.

**Step 6a. Create an empty database to restore into.**

`createdb` makes a new database named `salesdb_copy`. `-T template0` starts it from the clean built-in template.

```powershell
docker exec -u postgres pgdemo createdb -T template0 salesdb_copy
```

Expected: no output.

**Step 6b. Restore the dump into it.**

`pg_restore` replays the dump into `salesdb_copy`: it creates the tables, loads the rows, then builds the indexes and constraints.

```powershell
docker exec -u postgres pgdemo pg_restore -d salesdb_copy /backups/salesdb.dump
```

Expected: no output.

Comment: Two steps. Create an empty database, then rebuild into it. The restore time is the time it takes to rebuild, not the time it takes to copy files.

**Step 7a. Count the orders in the original.**

Runs one query in `salesdb`.

```powershell
docker exec -u postgres pgdemo psql -d salesdb -c "SELECT count(*) FROM orders;"
```

Expected: `1000`.

**Step 7b. Count the orders in the restored copy.**

Runs the same query in `salesdb_copy`.

```powershell
docker exec -u postgres pgdemo psql -d salesdb_copy -c "SELECT count(*) FROM orders;"
```

Expected: `1000`. In pgAdmin, right-click Databases and choose Refresh: `salesdb_copy` appears.

### Lead-out

Comment: That gave us one database at one moment. It cannot move forward from that moment. For that we need the other family of backup.

### SQL Server comparison

- It resembles `BACKUP DATABASE`: per database, one file, restore under a new name.
- It differs in three ways: it is logical, so a restore rebuilds everything; it captures one moment and nothing can be rolled forward onto it; roles are not included.
- A better way to think of it: a consistent, selective export. The PostgreSQL documentation says it is generally not the right choice for regular production backups.

### Leave in place

Keep `salesdb_copy` and the dump file. Demo 2 uses `salesdb_copy` to show that a base backup includes every database.

### If something goes wrong

| Problem | Check |
|---|---|
| `Permission denied` writing `/backups/salesdb.dump` | `-u postgres` is missing from the command |
| `database "salesdb_copy" already exists` | The demo was run before. Start over with a full reset (Part 11) |
| `pg_restore` reports objects that already exist | The target was not empty. Drop and recreate `salesdb_copy` |

---

## Part 8. Demo 2: Physical Base Backup (pg_basebackup)

Every command is typed in **[WINDOWS POWERSHELL]** from the demo folder. Each one runs a PostgreSQL program **inside the Linux container** `pgdemo`, so paths such as `/backups` are container paths, not Windows paths. Run the steps in the order they are numbered, one command at a time.

### Takeaway

A base backup is a physical copy of the whole cluster: every database, the shared system data and the configuration files, taken while the server keeps running. There is no way to ask for one database. What lands on disk is a data directory, not a single backup file. Because the files are copied while they are changing, the copy becomes consistent only when the write-ahead log from the backup period is replayed over it, which is why the backup carries that log with it. A base backup is the starting point of every physical restore and of point-in-time recovery.

### Configuration

**[POSTGRESQL CONFIGURATION]** Nothing to change. `pg_basebackup` connects using the replication protocol, and the defaults in this image already allow that for local connections.

### Lead-in

Comments:

- Same server. This time the backup is taken the way PostgreSQL thinks about storage.
- Archiving has been on since the server started, so every WAL segment from this backup onward is being kept.

### Steps

**Step 1. Take the base backup.**

`pg_basebackup` copies the cluster's data directory into `/backups/base1`.

- `-D` is the target folder. It is created if it does not exist. If it exists, it must be empty.
- `-c fast` asks for an immediate checkpoint instead of waiting for the next scheduled one. The backup starts sooner, with a short burst of disk activity. The backup is just as consistent either way.
- `-P` prints approximate progress. You cannot set how often it reports.
- `-l` attaches a label.

```powershell
docker exec -u postgres pgdemo pg_basebackup -D /backups/base1 -c fast -P -l "demo base backup"
```

Expected: `waiting for checkpoint`, then two progress lines, the last ending `(100%), 1/1 tablespace`.

Comment: There is no database name in that command, and nowhere to put one. The backup is always the whole cluster.

**Step 2. Look at what was written.**

Lists the top level of the backup folder.

```powershell
docker exec -u postgres pgdemo ls -l /backups/base1
```

Expected: `PG_VERSION`, `backup_label`, `backup_manifest`, `base`, `global`, `pg_wal`, `postgresql.conf`, `pg_hba.conf` and the other entries of a data directory.

Comment: This is not a .bak file. It is a copy of the data directory, and the configuration files came with it.

**Step 3. Read the backup label.**

Prints the small text file that `pg_basebackup` placed in the backup.

```powershell
docker exec -u postgres pgdemo cat /backups/base1/backup_label
```

Expected: lines beginning `START WAL LOCATION`, `CHECKPOINT LOCATION`, `BACKUP METHOD`, `START TIME`, and `LABEL: demo base backup`.

Comment: There is no msdb. This file is how PostgreSQL knows where recovery from this backup must begin.

**Step 4a. List the databases and their internal numbers.**

Queries the catalog for each database's name and its identifier (oid).

```powershell
docker exec -u postgres pgdemo psql -c "SELECT oid, datname FROM pg_database ORDER BY oid;"
```

Expected: six rows, in two groups.

- `template1`, `template0` and `postgres`: the built-in databases, numbered 1, 4 and 5.
- `salesdb`, `hrdb` and `salesdb_copy`: the demo databases, each with a five-digit number. Your five-digit numbers may differ.

**Step 4b. List the per-database folders inside the backup.**

Each database is stored in a folder named after its number. `-v` sorts the names as numbers, smallest first, so they line up with step 4a. `-1` prints one name per line.

```powershell
docker exec -u postgres pgdemo ls -1v /backups/base1/base
```

Expected: six folder names, in the same order as the numbers from step 4a.

Comment: Six databases, six folders. This is the whole cluster, seen on disk.

**Step 5. Compare the size with the dump from Demo 1.**

`du -sh` prints the total size of the backup folder and of the dump file.

```powershell
docker exec -u postgres pgdemo du -sh /backups/base1 /backups/salesdb.dump
```

Expected: about `63M` for the base backup and `12K` for the dump.

Comment: The dump holds the rows of one database. The base backup holds every data file of the whole cluster, plus the write-ahead log it needs. The progress figure in step 1 was smaller because it is an estimate made without that log.

**Step 6. Verify the backup.**

`pg_verifybackup` checks every file against the checksums in `backup_manifest`, and checks that the write-ahead log the backup needs is present and readable.

```powershell
docker exec -u postgres pgdemo pg_verifybackup /backups/base1
```

Expected: `backup successfully verified`.

Comment: Verification is not a restore test. The documentation says so itself.

### Lead-out

Comment: That is the starting point. To move forward from it, the log is needed.

### SQL Server comparison

- It resembles a full backup: online, physical, the first thing laid down in a restore.
- It differs in three ways: its scope is the cluster; it is a directory tree rather than one file; no single database can be restored from it.
- A better way to think of it: a copy of the data directory, taken while the server runs, which log replay makes consistent.
- On differentials: PostgreSQL 17 and later can take incremental base backups, but they must be combined into a full backup before use. That is covered on a slide, not here.

### Leave in place

**Do not delete `/backups/base1`.** Demo 4 restores from it.

### If something goes wrong

| Problem | Check |
|---|---|
| `directory "/backups/base1" exists but is not empty` | A previous run left it. Start over with a full reset (Part 11) |
| `no pg_hba.conf entry for replication connection` | The image defaults have changed. Run the preflight and read its last section |
| `Permission denied` | `-u postgres` is missing from the command |

**In the session: back to the slides here.** Demos 3 and 4 run together later. Leave the environment running and do not reset it.

---

## Part 9. Demo 3: WAL Archiving

Every command is typed in **[WINDOWS POWERSHELL]** from the demo folder. Each one runs a PostgreSQL program **inside the Linux container** `pgdemo`, so paths such as `/walarchive` are container paths, not Windows paths. Run the steps in the order they are numbered, one command at a time.

### Takeaway

The write-ahead log (WAL) is one stream for the whole cluster, cut into segment files of a fixed size, 16 MB by default. Archiving means the server hands each finished segment to a command that copies it somewhere safe. That happens when a segment is complete, not on a schedule. Committed work sitting in an unfinished segment has not been archived, however long ago it was committed, so the exposure on a quiet server is "everything since the last full segment". A forced switch, or the `archive_timeout` setting, closes the segment early. Archiving is the closest PostgreSQL concept to log backups, and it behaves differently in exactly this respect.

### Configuration

**[POSTGRESQL CONFIGURATION]** Already set for this demo in `docker-compose.yml`. The `postgresql.conf` form is:

```
wal_level = replica          # the default; enough for archiving and point-in-time recovery
archive_mode = on            # changing it needs a server restart
archive_command = 'test ! -f /walarchive/%f && cp %p /walarchive/%f'
```

`%p` is the source: the server replaces it with the path of the finished segment in its own `pg_wal` folder. `%f` is the file name alone. `/walarchive` is the destination. The command is Linux shell because the server runs in a Linux container. It is the example from the PostgreSQL documentation, which calls it an example and not a recommendation.

Comment: Nothing in this setup limits how long archived WAL is kept. The server does not clean up this archive. That is the job of a backup tool such as pgBackRest or Barman, or of your own process, for example `pg_archivecleanup` run by hand.

### Lead-in

Comment: Archiving has been switched on since the container started. The question is whether it is doing anything.

### Steps

**Step 1. Show the three settings.**

Queries the server's current values for the settings that control archiving.

```powershell
docker exec -u postgres pgdemo psql -c "SELECT name, setting FROM pg_settings WHERE name IN ('wal_level','archive_mode','archive_command');"
```

Expected: three rows.

- `archive_command`: the command the server runs once for each finished WAL segment, to copy it to the archive. The command shown is the one from the Configuration section.
- `archive_mode | on`: archiving is switched on. Changing it needs a server restart.
- `wal_level | replica`: how much detail the server writes to the WAL. `replica` is the default and is enough for archiving and point-in-time recovery.

Comment: This is the nearest thing to a recovery model: two settings and a command, for the whole server rather than per database.

**Step 2. Look at the archive.**

Lists the archive folder with sizes and times.

```powershell
docker exec -u postgres pgdemo ls -l /walarchive
```

Expected: several files of exactly 16777216 bytes with 24-character names, and one small file ending in `.backup`.

Comment: Every segment is the same size. The first eight characters of each name are the timeline, which matters at the end of Demo 4. The small `.backup` file was written by the base backup in Demo 2. Times are UTC.

**Step 3. Find out where the server is writing now.**

Asks for the current write position in the log and the name of the segment file that position falls in.

```powershell
docker exec -u postgres pgdemo psql -c "SELECT pg_current_wal_lsn(), pg_walfile_name(pg_current_wal_lsn());"
```

Expected: a position, and a file name one higher than the newest file in the archive.

Comment: That segment is still being filled, so it is not in the archive.

**Step 4. Do some work.**

Updates 500 rows in `salesdb.orders` and commits. Demo 4 checks for these rows later.

```powershell
docker exec -u postgres pgdemo psql -d salesdb -c "UPDATE orders SET note = 'touched in demo 3' WHERE order_id <= 500;"
```

Expected: `UPDATE 500`.

**Step 5. Look at the archive again.**

The same listing as step 2.

```powershell
docker exec -u postgres pgdemo ls -l /walarchive
```

Expected: **no new file.** The listing is identical to step 2.

Comment: Five hundred committed updates and nothing new in the archive. In SQL Server terms, no log backup has happened. The current segment is not full, so it has not been shipped. If this server were lost now, those updates would exist only in its own `pg_wal` folder.

**Step 6a. Force a segment switch.**

`pg_switch_wal()` closes the current segment and starts a new one, which makes the closed one eligible for archiving.

```powershell
docker exec -u postgres pgdemo psql -c "SELECT pg_switch_wal();"
```

Expected: a log position.

**Step 6b. Look at the archive a third time.**

```powershell
docker exec -u postgres pgdemo ls -l /walarchive
```

Expected: one new 16 MB file, with the name seen in step 3. If it is not there yet, wait two seconds and list again.

Comment: The switch closed the segment and the archiver shipped it. It is still 16 MB although it holds only 500 small updates. On a real server, `archive_timeout` forces a switch at a set interval so a quiet system still ships regularly.

**Step 7. Ask the server how archiving is going.**

Reads the archiver's statistics. `-x` prints one column per line.

```powershell
docker exec -u postgres pgdemo psql -x -c "SELECT archived_count, last_archived_wal, last_archived_time, failed_count FROM pg_stat_archiver;"
```

Expected: `archived_count` above zero, `last_archived_wal` equal to the new file, `failed_count` of 0.

Comment: `failed_count` is the number to alert on. If the archive command keeps failing, the server keeps every segment and retries, the `pg_wal` folder grows, and when that disk fills the server stops.

### Lead-out

Comment: Both halves now exist: a base backup and a stream of archived WAL. Time to break something.

### SQL Server comparison

- It resembles log backups: the archive is what gets replayed after the base backup is restored.
- It differs in three ways: it is not scheduled; it is one stream for all databases; exposure is governed by segment completion and `archive_timeout` rather than by a job.
- A better way to think of it: a conveyor belt of 16 MB boxes. The server ships each finished box using the command it was given.

### Leave in place

Everything. Demo 4 needs every file in the archive. Never delete files from `/walarchive` by hand; a gap breaks recovery.

Steps 3 to 7 can be repeated. Each pass adds one file to the archive.

### If something goes wrong

| Problem | Check |
|---|---|
| `/walarchive` is empty at step 2 | Run step 7. A `failed_count` above zero points to folder permissions |
| No new file after step 6b | Wait two seconds and list again, then run step 7 |
| Step 5 shows a new file | The server happened to switch segments by itself. Harmless; continue |

---

## Part 10. Demo 4: Point-in-Time Recovery

Every command is typed in **[WINDOWS POWERSHELL]** from the demo folder. Each one runs **inside a Linux container**: `pgdemo` is the original server and `pgrestore` is the recovered one. Run the steps in the order they are numbered, one command at a time.

Two rules for this demo: run step 3 only once, and do not skip step 6.

### Takeaway

Point-in-time recovery needs three things: a base backup, an unbroken run of archived WAL from that backup to the moment wanted, and a target. There is no RESTORE command. The base backup is copied into an empty data directory, a few lines of configuration say where the archived WAL is and where to stop, an empty file named `recovery.signal` tells the server to start in recovery, and then the server is started. The server fetches each WAL segment it needs by itself and replays up to the target. Recovery covers the whole cluster, so every database goes back to the same moment, and when it finishes the server is on a new timeline. To get one table or one database back without rewinding the others, recover the cluster on a second server and copy the needed data across with the logical tools.

### Configuration

**[POSTGRESQL CONFIGURATION]** Written into the recovered server's `postgresql.conf` by the staging script in step 6:

```
restore_command = 'cp /walarchive/%f %p'
recovery_target_time = '<the time saved in step 3, with a numeric UTC offset>'
recovery_target_action = 'promote'
```

`restore_command` is how the server fetches a segment by name. `recovery_target_time` is where to stop. `recovery_target_action = 'promote'` brings the server online when the target is reached; the default would be to pause and wait.

### Lead-in

Comment: It is 10:14. Orders are flowing.

### Steps

**Step 1. Starting state.**

Counts the orders on the original server.

```powershell
docker exec -u postgres pgdemo psql -d salesdb -c "SELECT count(*) FROM orders;"
```

Expected: `1000`.

**Step 2. Normal business in both databases.**

Runs a short SQL script that adds five orders marked `PITR-GOOD` to `salesdb` and one entry to the activity log in `hrdb`, then shows the results.

```powershell
docker exec -u postgres pgdemo psql -X -f /demo/demo4_good_business.sql
```

Expected: `orders_total` 1005, `good_new_orders` 5, and one log row: `GOOD: written before the mistake`.

Comment: Five new orders in sales and one entry in HR. This is work that must not be lost, and all of it happened after the base backup.

**Step 3. Mark the last known good moment. Run this once only.**

Runs a script that saves the server's current time to a file in `/backups`, creates a named restore point called `before_cleanup`, and then waits three seconds so that the mistake is clearly later.

```powershell
docker exec -u postgres pgdemo bash /demo/demo4_mark_good_point.sh
```

Expected: three lines: the saved time ending `+00`, the restore point name `before_cleanup`, and the file path.

Comment: In real life this time is found afterwards, from logs or from the person who made the mistake. It is saved here so the demo is repeatable. The named restore point is the PostgreSQL counterpart of a marked transaction.

**Step 4a. The mistake.**

Deletes every row from `orders` and commits.

```powershell
docker exec -u postgres pgdemo psql -d salesdb -c "DELETE FROM orders;"
```

Expected: `DELETE 1005`.

Comment: Someone forgot the WHERE clause.

**Step 4b. Meanwhile, HR keeps working.**

Adds a second entry to the activity log in `hrdb`, a different database on the same server.

```powershell
docker exec -u postgres pgdemo psql -d hrdb -c "INSERT INTO activity_log (message) VALUES ('AFTER: written after the mistake');"
```

Expected: `INSERT 0 1`.

Comment: Keep an eye on this row. It was written after the mistake, in a database nobody intends to restore.

**Step 4c. Confirm the damage.**

Counts the orders again.

```powershell
docker exec -u postgres pgdemo psql -d salesdb -c "SELECT count(*) FROM orders;"
```

Expected: `0`.

**Step 5. Capture the tail.**

Runs a script that forces a WAL segment switch and then waits until that segment has appeared in the archive.

```powershell
docker exec -u postgres pgdemo bash /demo/demo4_archive_tail.sh
```

Expected: `Current WAL segment`, then a line beginning `ARCHIVED`.

Comment: In SQL Server this would be a tail-log backup. Here the most recent changes are in a segment that has not been shipped, so the switch is forced and the script waits for the file to arrive. Without this, the archive would stop short of the target and recovery would end with a fatal error.

**Step 6. Stage the recovery on a second server. Do not skip this step.**

Starts a temporary container for `pgrestore`, with PostgreSQL not running, and runs the staging script in it. The script does four things: copies the base backup into the empty data directory, removes the old WAL files that came with it, appends the three recovery settings to `postgresql.conf`, and creates the empty file `recovery.signal`. The word `time` at the end selects recovery to the saved time.

```powershell
docker compose run --rm --no-deps --user postgres --entrypoint bash pgrestore /demo/demo4_prepare_restore.sh time
```

Expected: four lines numbered `1/4` to `4/4`, the three settings, a listing of `recovery.signal`, and `Staged.`

Comment: Four things, straight from the documentation, and none of them is a RESTORE command. The stage has been set; nothing has been recovered yet.

**Step 7a. Start the second server.**

Starts the `pgrestore` container. On start-up the server finds `recovery.signal`, fetches archived WAL using `restore_command`, replays up to the saved time, and comes online.

```powershell
docker compose --profile restore up -d pgrestore
```

Expected: `Container pgrestore Started`.

**Step 7b. Read what recovery did.**

Prints the recovered server's log. Wait about five seconds after step 7a.

```powershell
docker logs pgrestore
```

Expected, among the log lines (segment and transaction numbers will differ):

```
starting point-in-time recovery to <saved time>
restored log file "0000000100000000000000NN" from archive
consistent recovery state reached at ...
recovery stopping before commit of transaction NNN, time ...
last completed transaction was at log time ...
selected new timeline ID: 2
archive recovery complete
database system is ready to accept connections
```

Comments:

- Nobody applied those log files. The server asked for each one by name. It stopped before the commit of one particular transaction, and that transaction is the delete.
- The lines reading `cp: cannot stat '/walarchive/0000000N.history'` are not errors. The server is asking the archive whether other timelines exist. None do.

**Step 8a. Orders on the original server.**

Counts all orders, the five good new ones, and the 500 updated in Demo 3.

```powershell
docker exec -u postgres pgdemo psql -d salesdb -c "SELECT count(*) AS total, count(*) FILTER (WHERE note = 'PITR-GOOD') AS good_new, count(*) FILTER (WHERE note = 'touched in demo 3') AS demo3 FROM orders;"
```

Expected: `0 | 0 | 0`.

**Step 8b. Orders on the recovered server.**

The same query, sent to `pgrestore`.

```powershell
docker exec -u postgres pgrestore psql -d salesdb -c "SELECT count(*) AS total, count(*) FILTER (WHERE note = 'PITR-GOOD') AS good_new, count(*) FILTER (WHERE note = 'touched in demo 3') AS demo3 FROM orders;"
```

Expected: `1005 | 5 | 500`.

Comment: All 1005 orders. The five new ones are there and so are the 500 updates from Demo 3. None of that was in the base backup. It all came from WAL.

**Step 8c. HR log on the original server.**

Lists the activity log entries in `hrdb`.

```powershell
docker exec -u postgres pgdemo psql -d hrdb -c "SELECT message FROM activity_log ORDER BY log_id;"
```

Expected: two rows, `GOOD...` and `AFTER...`.

**Step 8d. HR log on the recovered server.**

The same query, sent to `pgrestore`.

```powershell
docker exec -u postgres pgrestore psql -d hrdb -c "SELECT message FROM activity_log ORDER BY log_id;"
```

Expected: one row, `GOOD...`.

Comment: The HR entry written after the mistake is gone on the recovered server, although nobody asked for HR to go back in time. Recovery is for the whole cluster. This is the largest difference from restoring one SQL Server database.

In pgAdmin, register the recovered server now (right-click Servers, Register, Server): name `Demo RESTORED (pgrestore)`, host `localhost`, port `54319`, maintenance database `postgres`, username `postgres`, password `DemoOnly-NotForProd-2026`, "Save password" on. Both servers then appear in the tree, each with its own `salesdb` and `hrdb`.

Comment: The recovered server accepts the same login and password because roles are part of the base backup.

**Step 9a. Which timeline is the recovered server on?**

Reads the timeline number from the server's control data.

```powershell
docker exec -u postgres pgrestore psql -c "SELECT timeline_id FROM pg_control_checkpoint();"
```

Expected: `2`.

Comment: The original server is on timeline 1. Every completed archive recovery starts a new timeline, so the recovered server is on 2, as the log in step 7b announced. WAL written from now on carries the new number, so it cannot overwrite the original history.

**Step 9b. Look at its WAL file names.**

Lists the recovered server's own `pg_wal` folder.

```powershell
docker exec -u postgres pgrestore ls /var/lib/postgresql/18/docker/pg_wal
```

Expected: `00000002.history` and file names beginning `00000002`. A file beginning `00000001` may also be listed, the last segment from the old timeline. Segment numbers may differ.

Comment: Where the same segment number appears under both timelines, that is the point where history branched.

**Step 9c. Check whether recovery.signal is still there.**

Tries to list the file that step 6 created.

```powershell
docker exec -u postgres pgrestore ls /var/lib/postgresql/18/docker/recovery.signal
```

Expected: `No such file or directory`.

Comment: Timeline 2. History has branched and the file names show it. The server removed `recovery.signal` itself when recovery finished, so a restart will not begin recovery again.

**Step 10. Bring only the orders home.**

Runs a script inside `pgrestore` that uses `pg_dump` to export just the rows of the `orders` table from the recovered server and loads them into the original server. `-e PGPASSWORD=...` supplies the demo password for the connection between the two containers. DEMO ONLY - DO NOT USE IN PRODUCTION.

```powershell
docker exec -e PGPASSWORD=DemoOnly-NotForProd-2026 pgrestore bash /demo/demo4_copy_orders_back.sh
```

Expected: `Rows in primary before: 0`, then `Rows in primary after : 1005`.

Comment: This is how one table comes back without rewinding HR: recover the cluster somewhere else, then use the logical tools from Demo 1 to copy across what is needed. Physical to go back in time, logical to be selective.

### Lead-out

Comment: The WAL file names now begin 00000002. That is a new timeline.

### What the results should be

| Check | Original (`pgdemo`) | Recovered (`pgrestore`) |
|---|---|---|
| `salesdb.orders` total, before step 10 | 0 | 1005 |
| Orders with note `PITR-GOOD` | 0 | 5 |
| Orders with note `touched in demo 3` | 0 | 500 |
| `hrdb.activity_log` rows | 2 (GOOD, AFTER) | 1 (GOOD) |
| Timeline | 1 | 2 |
| `recovery.signal` present | not applicable | no |

### SQL Server comparison

| In SQL Server | In PostgreSQL |
|---|---|
| Tail-log backup | `pg_switch_wal()` and wait for the archive |
| `RESTORE DATABASE ... WITH NORECOVERY` | Copy the base backup into an empty data directory |
| `RESTORE LOG ...` for each file, in order | The server fetches each segment itself with `restore_command` |
| `STOPAT = '...'` | `recovery_target_time = '...'` |
| `WITH RECOVERY` | `recovery_target_action = 'promote'` |
| One database restored | The whole cluster recovered |

### Run the recovery again (steps 6 onward)

Stops and removes only the recovered server's container. The original server, the archive and the backups are untouched:

```powershell
docker compose --profile restore rm -sf pgrestore
```

Deletes only the recovered server's data volume, so staging starts from empty:

```powershell
docker volume rm pgdemo_restore_data
```

Then repeat from step 6. To recover to the named restore point instead of the saved time, end the step 6 command with `name` instead of `time`.

Anything earlier than step 6 needs a full reset (Part 11 of this guide) followed by Demos 2 and 3 again.

### If something goes wrong

| Problem | Cause | Fix |
|---|---|---|
| Step 7b shows `Database is uninitialized and superuser password is not specified` | Step 6 was skipped. The container refuses to create an empty cluster on purpose | Run the first command under "Run the recovery again", then step 6, then step 7a |
| Step 6 says `already holds a cluster` | A previous attempt staged it | Run both commands under "Run the recovery again", then step 6 |
| Step 5 prints `NOT ARCHIVED` | The archive command is failing | Run Demo 3 step 7 and read `failed_count` |
| Step 7b says recovery ended before the target was reached | Step 5 was skipped | Run step 5, then both commands under "Run the recovery again", then step 6 |
| Step 8b shows 0 orders | Step 3 was run again after the delete, so the saved time is too late | Run the recovery again using `name` instead of `time` |
| Step 8b or 8d is refused | The server is still recovering | Repeat step 7b, wait a few seconds, try again |

---

## Part 11. Run it all again

To start over with a clean environment, repeat Part 5 from step 5.1. Step 5.3 wipes the previous run and the following steps rebuild the starting state. Then remove the "Demo RESTORED (pgrestore)" entry from pgAdmin (Part 6) and run the four demos again.

To repeat only the recovery in Demo 4, use "Run the recovery again" at the end of Part 10. That keeps the original server, the archive and the backups.

## Part 12. Remove everything when you are finished

Removes the containers, the network and all four data volumes:

```powershell
docker compose --profile restore down -v
```
Lists the PostgreSQL images on this computer, with an IMAGE ID for each:

```powershell
docker image ls postgres
```
Deletes the downloaded image. Replace `<IMAGE ID>` with the value from the list above:

```powershell
docker image rm <IMAGE ID>
```
Then delete the demo folder and remove the two server entries from pgAdmin. Docker Desktop and pgAdmin can be uninstalled from Windows Settings if you no longer want them.

## Part 13. If something goes wrong during setup

Problems inside a demo are listed at the end of that demo's part.

| Symptom | What to try | What it does |
|---|---|---|
| `docker` is not recognized, or "cannot connect to the Docker daemon" | Start Docker Desktop and wait for the engine to be running | |
| `docker compose up -d` says no configuration file found | `cd` into the demo folder first | Compose reads `docker-compose.yml` from the current folder |
| The wait loop never returns, or the container is not healthy | `docker logs pgdemo --tail 50` | Shows the last 50 lines of the PostgreSQL container's log, where the reason is usually stated |
| "port is already allocated" | See step 5.2 | |
| Preflight shows a FAIL on row counts or missing databases | Repeat Part 5 from step 5.3 | The script that creates the databases only runs on a brand-new, empty data volume |
| Error containing `$'\r': command not found` | Copy the `setup` folder again from the master copy (Part 4) | Restores the LF line endings |
| `Permission denied` under `/walarchive` or `/backups` | `docker logs pgdemo-volume-init` | Shows the output of the helper that sets folder ownership |
| Archive not filling | `docker exec -u postgres pgdemo psql -x -c "SELECT * FROM pg_stat_archiver;"` | Shows the archiver's counters, including `failed_count` |
| pgAdmin cannot connect | `docker compose ps` | Confirms the container is running and shows the port mapping |
| Two commands ran together as one | Paste and run one line at a time | |

## Part 14. Reference

### Fixed names

| Item | Value |
|---|---|
| Image | `postgres:18.7`, pinned by digest in `docker-compose.yml` |
| Original server: container / port on Windows | `pgdemo` / `54318` |
| Recovered server: container / port on Windows | `pgrestore` / `54319` |
| Superuser / password | `postgres` / `DemoOnly-NotForProd-2026` (DEMO ONLY) |
| Databases | `salesdb` (customers, orders), `hrdb` (employees, activity_log) |
| Data directory (in container) | `/var/lib/postgresql/18/docker` |
| WAL archive (in container) | `/walarchive` |
| Backups (in container) | `/backups` |
| Base backup | `/backups/base1` |
| Logical dump | `/backups/salesdb.dump` |
| Saved recovery time | `/backups/pitr_target_time.txt` |
| Named restore point | `before_cleanup` |
| Scripts (in container) | `/demo` (a read-only view of the `setup` folder) |
| Docker volumes | `pgdemo_primary_data`, `pgdemo_restore_data`, `pgdemo_walarchive`, `pgdemo_backups` |

### Getting to a psql prompt

psql is the PostgreSQL command-line client. It is already inside the `pgdemo` container, so nothing needs to be installed on Windows.

Runs psql inside the container and leaves you at its prompt, `postgres=#`:

```powershell
docker exec -it pgdemo psql -U postgres
```
The same, opened directly on a demo database. The prompt becomes `salesdb=#`:

```powershell
docker exec -it pgdemo psql -U postgres -d salesdb
```
Typed at the psql prompt, not in PowerShell. Quits psql and returns to PowerShell:

```
\q
```

| Prompt | Where you are | What goes here |
|---|---|---|
| `PS C:\...>` | PowerShell on Windows | `docker` commands |
| `postgres=#` | psql inside the container | SQL statements and backslash commands |
| `postgres-#` | psql, waiting for the end of a statement | Type `;` and press Enter |

| psql command | What it does |
|---|---|
| `\l` | Lists the databases in the cluster |
| `\c salesdb` | Switches to another database |
| `\dt` | Lists the tables in the current database |
| `\q` | Quits |

## Part 15. For the presenter

Nothing travels with the files except the files. The image, the containers, the volumes and the pgAdmin registrations are created again on every computer. A clean run on one computer is not proof for another.

On the computer you will present from:

1. Do Parts 2 to 6, then run all four demos once from start to finish.
2. Time each demo while talking through it.
3. Do Part 11, so the session starts from a clean environment with the preflight passing.
4. After that clean run, do not update Docker Desktop before the session.
5. Set the terminal and pgAdmin font sizes for the room.
6. Confirm the demos run with the network disconnected.
