# Usage Guide

## Manual Backups
- Full Backup: `./scripts/backup.sh --full ~/critical_data`
- Incremental Backup: `./scripts/backup.sh --incremental ~/critical_data`
- Monthly Full Backup: `./scripts/backup.sh --monthly ~/critical_data`

## Interactive Restore
Run `./scripts/restore.sh`:
- Choose `1..N` to restore a specific archive.
- Choose `A` for Point-in-Time recovery (Latest Full + all subsequent Incrementals).
- Choose `V` to verify SHA-256 integrity of all backups.
