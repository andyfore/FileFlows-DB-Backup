#!/bin/bash
#
# Multi-database PostgreSQL backup for unRAID User Scripts.
# Based on: https://fileflows.com/docs/guides/unraid/postgres-db-backup
#
# Backs up each database listed in DATABASES, gzip-compresses the dump,
# and prunes old backups per database (keeps the newest MAX_BACKUPS files).

set -euo pipefail

# --- Configuration (edit these) ---

# Backup destination on the unRAID array
backup_dir="/mnt/user/backups/postgres"

# PostgreSQL Docker container name on unRAID
container="postgresql15"

# Databases to back up (add or remove entries as needed)
DATABASES=(
    "FileFlows"
    # "OtherDatabase"
)

# Keep this many backup files per database (oldest removed first)
MAX_BACKUPS=30

# --- Backup ---

backup_one_database() {
    local db_name="$1"
    local backup_file="${backup_dir}/${db_name}-$(date +%Y-%m-%d).tar.gz"

    echo "Backing up database: ${db_name}"

    if ! docker exec "$container" pg_dump -U postgres -F t "$db_name" | gzip > "$backup_file"; then
        echo "Backup failed for database: ${db_name}" >&2
        return 1
    fi

    echo "Saved: ${backup_file}"
}

prune_old_backups() {
    local db_name="$1"
    local backup_count
    local files_to_delete

    backup_count=$(find "$backup_dir" -maxdepth 1 -type f -name "${db_name}-*.tar.gz" | wc -l)
    backup_count=${backup_count// /}

    if [ "$backup_count" -le "$MAX_BACKUPS" ]; then
        return 0
    fi

    files_to_delete=$((backup_count - MAX_BACKUPS))
    echo "Pruning ${files_to_delete} old backup(s) for ${db_name}"

    find "$backup_dir" -maxdepth 1 -type f -name "${db_name}-*.tar.gz" -printf '%T@ %p\n' \
        | sort -n \
        | head -n "$files_to_delete" \
        | cut -d' ' -f2- \
        | xargs -r rm --
}

main() {
    if [ ! -d "$backup_dir" ]; then
        echo "Backup directory does not exist: ${backup_dir}" >&2
        exit 1
    fi

    if [ "${#DATABASES[@]}" -eq 0 ]; then
        echo "No databases configured in DATABASES array." >&2
        exit 1
    fi

    local db_name
    local failed=0

    for db_name in "${DATABASES[@]}"; do
        if ! backup_one_database "$db_name"; then
            failed=1
            continue
        fi
        prune_old_backups "$db_name"
    done

    if [ "$failed" -ne 0 ]; then
        echo "One or more backups failed." >&2
        exit 1
    fi

    echo "All backups completed successfully."
}

main "$@"
