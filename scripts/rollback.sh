#!/bin/bash

# Responsibilities
# 1. Restore previous compose
# 2. Redeploy
# 3. Verify rollback succeeded

set -euo pipefail

validate_argument_count(){

    if [ $# -ne 3 ]; then
        echo "[ERROR] - Usage: $0 <backup_folder> <compose-dir> <script_dir>"
        exit 1
    fi
}

restore_previous_compose(){
    echo "[INFO] - validating backup directory"

    if [ ! -d "$COMPOSE_BACKUP_DIR" ]; then
        echo "[ERROR] - '$COMPOSE_BACKUP_DIR' directory not found"
        exit 1
    fi

    echo "[INFO] - Found '$COMPOSE_BACKUP_DIR' directory"

    PREVIOUS_COMPOSE=$(find "$COMPOSE_BACKUP_DIR" -type f -name "docker-compose*.yml" | sort | tail -n 1)

    if [ -z "$PREVIOUS_COMPOSE" ]; then
        echo "[ERROR] - no backup found"
        exit 1
    fi

    echo "[INFO] - $(basename "$PREVIOUS_COMPOSE") found"

}

deploy_previous_compose_version() {

    echo "[INFO] - Restoring $(basename "$PREVIOUS_COMPOSE")"

    cp "$PREVIOUS_COMPOSE" "$COMPOSE_DIR/docker-compose.yml"

    echo "[INFO] - Previous docker compose restored in the main dir"

    docker compose -f "$COMPOSE_DIR/docker-compose.yml" pull

    docker compose -f "$COMPOSE_DIR/docker-compose.yml" up -d

}


main (){


    echo "[WARNING] - Deployment failed, starting automatic rollback"

    validate_argument_count "$@"

    COMPOSE_BACKUP_DIR="$1"
    COMPOSE_DIR="$2"
    SCRIPT_DIR="$3"

    restore_previous_compose

    deploy_previous_compose_version

    if "$SCRIPT_DIR/health-check.sh" ; then
        echo "[SUCCESS] - Rollback completed successfully"
        return
    else
        echo "[ERROR] - Rollback failed"
        exit 1
    fi
}

main "$@"