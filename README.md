# **Back up every Postgres database on unRAID — not just one.**

A [FileFlows](https://fileflows.com)–style backup script extended for multiple databases. List your DB names in an array; each gets its own dated `.tar.gz` and retention cleanup.

```bash
DATABASES=(
    "FileFlows"
    "Sonarr"
    "Radarr"
)
```

| | |
|---|---|
| **Multiple databases** | Bash array at the top — add/remove names, run once |
| **Same workflow as FileFlows** | `docker exec` + `pg_dump` + gzip, unRAID User Scripts |
| **Per-DB retention** | Keeps the newest 30 backups per database (configurable) |
| **Fail-safe** | Reports which DB failed; exits non-zero if any backup fails |

Derived from the official [Postgres Database Backup](https://fileflows.com/docs/guides/unraid/postgres-db-backup) guide.

## Quick start

**Requires:** PostgreSQL in Docker on unRAID, [User Scripts](https://forums.unraid.net/topic/48286-plugin-user-scripts/) plugin.

1. Create a User Script named `FileFlows-DB-Backup`.
2. Edit the script:

```bash
nano /boot/config/plugins/user.scripts/scripts/FileFlows-DB-Backup/script
```

3. Paste the contents of [`fileflows-db-backup.sh`](./fileflows-db-backup.sh).
4. Set `backup_dir`, `container`, and the `DATABASES` array for your setup.
5. Run from User Scripts and confirm backups appear under `backup_dir`.

## Configuration

| Variable | Default | Description |
|---|---|---|
| `backup_dir` | `/mnt/user/backups/postgres` | Where `.tar.gz` files are written |
| `container` | `postgresql15` | Docker container name for Postgres |
| `DATABASES` | `("FileFlows")` | Bash array of database names to back up |
| `MAX_BACKUPS` | `30` | Oldest files pruned per database after each run |

Backup files are named `{DatabaseName}-YYYY-MM-DD.tar.gz`.

## Scheduling

In User Scripts, set the schedule (e.g. daily at 03:00). Each run backs up every database in `DATABASES` and prunes old files for each.

## License

[MIT](./LICENSE)
