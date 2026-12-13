#!/usr/bin/env bash
# ==============================================================================
# Project 3: Custom Automated Backup Script (Full & Incremental)
# Supports: tar + gzip compression, SHA-256 integrity, logging & email alerts
# ==============================================================================

set -euo pipefail

PROJECT_DIR="$HOME/Custom-Backup-Restore-System"
SOURCE_DIR="${2:-$HOME/critical_data}"
BACKUP_BASE="$PROJECT_DIR/backups"
FULL_DIR="$BACKUP_BASE/full"
INC_DIR="$BACKUP_BASE/incremental"
SNAPSHOT_FILE="$BACKUP_BASE/snapshot.snar"
LOG_FILE="$PROJECT_DIR/logs/backup.log"
ALERT_EMAIL="${BACKUP_EMAIL:-singhprakhar125@gmail.com}"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")

mkdir -p "$FULL_DIR" "$INC_DIR" "$PROJECT_DIR/logs"
chmod 700 "$BACKUP_BASE" "$FULL_DIR" "$INC_DIR"

log_msg() {
    local level="$1"
    local message="$2"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $message" | tee -a "$LOG_FILE"
}

send_notification() {
    local status="$1"
    local subject="[Backup $status] Custom Backup System ($TIMESTAMP)"
    local body="$2"

    if command -v mail >/dev/null 2>&1; then
        echo -e "$body" | mail -s "$subject" "$ALERT_EMAIL" 2>/dev/null || true
        log_msg "NOTIFY" "Email notification dispatched to $ALERT_EMAIL ($status)"
    else
        log_msg "NOTIFY" "Email alert logged (mailutils not installed): $subject -> $ALERT_EMAIL"
    fi
}

usage() {
    echo "Usage: $0 [--full | --incremental | --monthly] [source_directory]"
    exit 1
}

MODE="${1:---full}"

if [[ ! -d "$SOURCE_DIR" ]]; then
    log_msg "ERROR" "Source directory does not exist: $SOURCE_DIR"
    send_notification "FAILED" "Backup failed: Source directory $SOURCE_DIR not found."
    exit 1
fi

case "$MODE" in
    --full|--monthly)
        BACKUP_TYPE="FULL"
        PREFIX="full_backup"
        if [[ "$MODE" == "--monthly" ]]; then
            BACKUP_TYPE="MONTHLY_FULL"
            PREFIX="monthly_full_backup"
        fi
        TARGET_DIR="$FULL_DIR"
        ARCHIVE_NAME="${PREFIX}_${TIMESTAMP}.tar.gz"
        ARCHIVE_PATH="$TARGET_DIR/$ARCHIVE_NAME"

        # Naya Level-0 snapshot shuru karne ke liye purana snar hatayein
        rm -f "$SNAPSHOT_FILE"
        log_msg "INFO" "Starting $BACKUP_TYPE backup of '$SOURCE_DIR'..."

        tar --listed-incremental="$SNAPSHOT_FILE" -czpf "$ARCHIVE_PATH" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"
        ;;

    --incremental)
        if [[ ! -f "$SNAPSHOT_FILE" ]]; then
            log_msg "WARN" "No base snapshot found. Performing initial FULL backup first..."
            exec "$0" --full "$SOURCE_DIR"
        fi
        BACKUP_TYPE="INCREMENTAL"
        TARGET_DIR="$INC_DIR"
        ARCHIVE_NAME="inc_backup_${TIMESTAMP}.tar.gz"
        ARCHIVE_PATH="$TARGET_DIR/$ARCHIVE_NAME"

        log_msg "INFO" "Starting $BACKUP_TYPE backup of '$SOURCE_DIR'..."
        tar --listed-incremental="$SNAPSHOT_FILE" -czpf "$ARCHIVE_PATH" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"
        ;;

    *)
        usage
        ;;
esac

# Archive ko lock karein aur SHA-256 checksum banayein
chmod 600 "$ARCHIVE_PATH"
(cd "$TARGET_DIR" && sha256sum "$ARCHIVE_NAME" > "${ARCHIVE_NAME}.sha256")
chmod 600 "${ARCHIVE_PATH}.sha256"

ARCHIVE_SIZE=$(du -h "$ARCHIVE_PATH" | cut -f1)
CHECKSUM=$(awk '{print $1}' "${ARCHIVE_PATH}.sha256")

log_msg "SUCCESS" "$BACKUP_TYPE backup completed: $ARCHIVE_NAME (Size: $ARCHIVE_SIZE, SHA256: ${CHECKSUM:0:16}...)"
send_notification "SUCCESS" "$BACKUP_TYPE backup succeeded.\nFile: $ARCHIVE_PATH\nSize: $ARCHIVE_SIZE\nSHA256: $CHECKSUM"
