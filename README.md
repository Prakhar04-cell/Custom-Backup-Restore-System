# Custom Backup and Restore System using Cron Jobs

An automated Linux backup and disaster recovery system built in Bash using `tar`, `gzip`, `sha256sum`, and `cron`.

## Features
- **Full, Incremental & Monthly Backups:** Snapshot-based (`snapshot.snar`) backups with `gzip` compression.
- **Security & Integrity:** Enforces `700`/`600` permissions and verifies `.sha256` checksums before restoring.
- **Interactive Recovery Console:** Supports single-archive restore and full point-in-time recovery (`Full + Incrementals`).
- **Cron Scheduling & Logging:** Automated daily, weekly, and monthly schedules with detailed logs and email alert hooks.
