#!/bin/bash
# Responsibilities
# 1. Timestamp backup
# 2. Retain latest 5 backup
# 3. cleanup old backups

set -euo pipefail

Timestamp_Format="%Y%m%d-%H%M%S"
Max_Backup=5

################################################################################################
#-----FUNCTIONS-----#
################################################################################################

validate_argument_count(){
    if [ $# -ne 2 ]; then
        echo "[ERROR] - Usage: $0 <compose-file> <backup-directory>"
        exit 1
    fi
}

file_check(){
    if [ ! -f "$COMPOSE_FILE" ]; then
        echo "[ERROR] - Compose file "$COMPOSE_FILE" does not exist"
        exit 1
    fi
}

create_backup_directory(){
    echo "[INFO] - Checking backup directory..."
    mkdir -p "$BACKUP_DIR"
    echo "[SUCCESS] -  Backup directory is ready"
}

create_backup(){
    echo "[INFO] - Creating Backup"
    timestamp=$(date +"$Timestamp_Format")
    cp "$COMPOSE_FILE" "$BACKUP_DIR/docker-compose-$timestamp.yml"
    echo "[SUCCESS] - Docker compose backup created successfully"
}

delete_old_backup(){
    total_backup_files=$(find "$BACKUP_DIR" -name "docker-compose-*.yml" -type f | wc -l)

    if [ "$total_backup_files" -le "$Max_Backup" ]; then
        echo "[INFO] - no backup files required to be deleted"
        return
    fi 

    files_to_delete=$((total_backup_files - Max_Backup))

    echo "[INFO] - Deleting old backups"
    find "$BACKUP_DIR" -name "docker-compose-*.yml" -type f | sort | head -n "$files_to_delete" | xargs rm -f
    echo "[SUCCESS] - Old Backups Removed"

}

################################################################################################
#-----MAIN-----#
################################################################################################


validate_argument_count "$@"

COMPOSE_FILE="$1"

file_check

BACKUP_DIR="$2"

create_backup_directory

create_backup

delete_old_backup

echo "[SUCCESS] - Backup process completed successfully"