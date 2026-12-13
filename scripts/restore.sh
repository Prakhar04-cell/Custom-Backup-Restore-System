#!/usr/bin/env bash
# ==============================================================================
# Project 3: Interactive Backup Restore & Integrity Verification Script
# ==============================================================================

set -euo pipefail

PROJECT_DIR="$HOME/Custom-Backup-Restore-System"
BACKUP_BASE="$PROJECT_DIR/backups"
FULL_DIR="$BACKUP_BASE/full"
INC_DIR="$BACKUP_BASE/incremental"
LOG_FILE="$PROJECT_DIR/logs/restore.log"
DEFAULT_RESTORE_DIR="$HOME/restored_data"

mkdir -p "$PROJECT_DIR/logs"

log_restore() {
    local level="$1"
    local message="$2"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $message" | tee -a "$LOG_FILE"
}

verify_integrity() {
    local archive_path="$1"
    local dir_name
    local base_name
    dir_name=$(dirname "$archive_path")
    base_name=$(basename "$archive_path")

    echo "------------------------------------------------------------"
    echo "Validating backup integrity: $base_name"

    if [[ ! -f "${archive_path}.sha256" ]]; then
        log_restore "ERROR" "Missing SHA-256 checksum file for $base_name!"
        return 1
    fi

    if (cd "$dir_name" && sha256sum -c "${base_name}.sha256" >/dev/null 2>&1); then
        echo "[PASS] SHA-256 checksum verified."
    else
        log_restore "ERROR" "SHA-256 checksum MISMATCH for $base_name! Archive corrupted."
        return 1
    fi

    if tar -tzf "$archive_path" >/dev/null 2>&1; then
        echo "[PASS] Gzip archive structure verified."
    else
        log_restore "ERROR" "Archive structure check failed for $base_name!"
        return 1
    fi

    log_restore "VERIFIED" "Integrity check passed for $base_name"
    return 0
}

extract_archive() {
    local archive_path="$1"
    local dest_dir="$2"
    mkdir -p "$dest_dir"
    tar --listed-incremental=/dev/null -xzpf "$archive_path" -C "$dest_dir"
    log_restore "RESTORED" "Extracted $(basename "$archive_path") -> $dest_dir"
}

clear
echo "============================================================"
echo "      CUSTOM BACKUP & RESTORE SYSTEM - RECOVERY CONSOLE     "
echo "============================================================"

mapfile -t BACKUPS < <(find "$FULL_DIR" "$INC_DIR" -maxdepth 1 -type f -name "*.tar.gz" 2>/dev/null | sort)

if [[ ${#BACKUPS[@]} -eq 0 ]]; then
    echo "No backups found in $BACKUP_BASE. Run backup.sh first."
    exit 1
fi

echo "Available Backups:"
for i in "${!BACKUPS[@]}"; do
    file="${BACKUPS[$i]}"
    size=$(du -h "$file" | cut -f1)
    type_tag="INCREMENTAL"
    [[ "$file" == *"/full/"* ]] && type_tag="FULL"
    printf "  [%d] %-11s | %-38s | %s\n" "$((i+1))" "$type_tag" "$(basename "$file")" "$size"
done

echo ""
echo "Recovery Options:"
echo "  [1-${#BACKUPS[@]}] Restore a specific backup archive by number"
echo "  [A]     Full Point-in-Time Recovery (Latest Full + subsequent Incrementals)"
echo "  [V]     Verify integrity of all backups without restoring"
echo "  [0]     Exit"
echo "------------------------------------------------------------"
read -rp "Select an option: " CHOICE

if [[ "$CHOICE" == "0" ]]; then
    echo "Exiting restore console."
    exit 0
fi

if [[ "$CHOICE" =~ ^[Vv]$ ]]; then
    for file in "${BACKUPS[@]}"; do
        verify_integrity "$file"
    done
    echo "All backup checks finished."
    exit 0
fi

read -rp "Enter destination directory [Press Enter for $DEFAULT_RESTORE_DIR, or type ~ to restore original]: " DEST_INPUT
DEST_DIR="${DEST_INPUT:-$DEFAULT_RESTORE_DIR}"
DEST_DIR="${DEST_DIR/#\~/$HOME}"
DEST_DIR="${DEST_DIR/\$HOME/$HOME}"

if [[ "$CHOICE" =~ ^[Aa]$ ]]; then
    LATEST_FULL=$(find "$FULL_DIR" -maxdepth 1 -type f -name "*.tar.gz" | sort | tail -n 1)
    if [[ -z "$LATEST_FULL" ]]; then
        log_restore "ERROR" "No FULL backup found for Point-in-Time recovery."
        exit 1
    fi

    echo "Starting Full Point-in-Time Recovery into: $DEST_DIR"
    verify_integrity "$LATEST_FULL"
    extract_archive "$LATEST_FULL" "$DEST_DIR"

    for inc in $(find "$INC_DIR" -maxdepth 1 -type f -name "*.tar.gz" -newer "$LATEST_FULL" | sort); do
        verify_integrity "$inc"
        extract_archive "$inc" "$DEST_DIR"
    done

    echo "------------------------------------------------------------"
    echo "[SUCCESS] Point-in-Time recovery completed in: $DEST_DIR"
    exit 0
fi

if [[ "$CHOICE" =~ ^[0-9]+$ ]] && (( CHOICE >= 1 && CHOICE <= ${#BACKUPS[@]} )); then
    SELECTED="${BACKUPS[$((CHOICE-1))]}"
    read -rp "Confirm restore of $(basename "$SELECTED") into '$DEST_DIR'? (y/n): " CONFIRM
    if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
        echo "Restore cancelled."
        exit 0
    fi

    verify_integrity "$SELECTED"
    extract_archive "$SELECTED" "$DEST_DIR"
    echo "------------------------------------------------------------"
    echo "[SUCCESS] Backup restored successfully to: $DEST_DIR"
else
    echo "Invalid selection."
    exit 1
fi
