#!/bin/bash
# Responsibilities -
# Validate Docker Compose syntax.
# Ensure the deployment file is safe to deploy.
# Detect blocked changes (e.g., PostgreSQL major version change in the future).

set -euo pipefail

################################################################################################
#-----FUNCTIONS-----#
################################################################################################

validate_argument_count(){
    if [ $# -ne 1 ]; then 
        echo "[WARNING] - Usage: $0 <new_compose-file>"
        exit 1
    fi
}


validate_docker_version(){
    if docker compose version > /dev/null 2>&1; then
        echo "[INFO] - Docker Found" 
    else
        echo "[ERROR] - Docker Compose not Found"
        exit 1
    fi
}


file_check(){
    if [ ! -f "$CANDIDATE_COMPOSE_FILE" ]; then
        echo "[ERROR] - COMPOSE FILE '$CANDIDATE_COMPOSE_FILE' DOES NOT EXIST."
        exit 1
    fi
}


compose_validation(){
    echo "Validating Compose file..."

    if docker compose -f "$CANDIDATE_COMPOSE_FILE" config > /dev/null 2>&1; then
        echo "[SUCCESS] - Compose Validation Completed Successfully"
    else 
        echo "[ERROR] - Validation failed"
        exit 1
    fi
}

################################################################################################
#-----MAIN-----#
################################################################################################

main (){ 

validate_argument_count "$@"

CANDIDATE_COMPOSE_FILE="$1"

validate_docker_version

file_check

compose_validation

}

main "$@"