#!/usr/bin/env bash
#
# archive-secure-project.sh
#
# Archive (and optionally compress) a secure project directory, remove its users from the associated group, and delete the group.
#
#  Usage:
#     archive-secure-project.sh <project_name> [--compress]
#
#  The script must be run as root (or via sudo).
#
#  Author:  Mark Anderson (adapted)
#  License: MIT
#  Version: 1.0   (2026-12-12)

set -euo pipefail
IFS=$'\n\t'

#####################
# Configuration
#####################
BASE_DIR="/opt/projects"
ARCHIVE_DIR="${BASE_DIR}/archived"
LOG_FILE="/var/log/create-secure-project.log"

# Default permissions for the archive directory (root only)
DIR_MODE="0700"

#####################
# Helper functions
#####################
log_msg() {
    local level="$1"
    local msg="$2"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    printf "%s [%s] %s\n" "$timestamp" "$level" "$msg" | tee -a "$LOG_FILE"
}

error_exit() {
    log_msg "ERROR" "$1"
    echo "ERROR: $1" >&2
    exit 1
}

usage() {
    cat <<EOF
Usage: $(basename "$0") <project_name> [--compress]

  <project_name>   Name of the project – also the name of the Unix group.
  --compress       Optional flag to compress the archived project into a .tar.gz file.

The script must be executed as root (or via sudo).

Example:
  sudo $(basename "$0") myproject --compress
EOF
    exit 1
}

#####################
# Main
#####################
# 1. Ensure we are root
if [[ "$(id -u)" -ne 0 ]]; then
    error_exit "This script must be run as root. Use sudo or become root."
fi

# 2. Parse arguments
if [[ $# -lt 1 ]]; then
    usage
fi

PROJECT_NAME="$1"
shift
COMPRESS=false
if [[ "$#" -gt 0 ]]; then
    if [[ "$1" == "--compress" ]]; then
        COMPRESS=true
    else
        usage
    fi
fi

# Validate project name (same rules as creation script)
if [[ ! "$PROJECT_NAME" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
    error_exit "Invalid project name '$PROJECT_NAME'. Must start with a letter or '_' and contain only lower‑case letters, digits, '_' or '-'."
fi

PROJECT_DIR="${BASE_DIR}/${PROJECT_NAME}"
if [[ ! -d "$PROJECT_DIR" ]]; then
    error_exit "Project directory '$PROJECT_DIR' does not exist."
fi

# Ensure archive base exists and has correct permissions
if [[ ! -d "$ARCHIVE_DIR" ]]; then
    log_msg "INFO" "Creating archive base directory '$ARCHIVE_DIR'..."
    mkdir -p "$ARCHIVE_DIR"
    chmod "$DIR_MODE" "$ARCHIVE_DIR"
    log_msg "INFO" "Archive base directory created with mode $DIR_MODE."
fi

# 3. Move the project directory to the archive location
TARGET_DIR="${ARCHIVE_DIR}/${PROJECT_NAME}"
log_msg "INFO" "Moving project directory '$PROJECT_DIR' to archive location '$TARGET_DIR'..."
mv "$PROJECT_DIR" "$TARGET_DIR"
# Restrict access to root only on the archived directory
chmod "$DIR_MODE" "$TARGET_DIR"
chown "root:root" "$TARGET_DIR"
log_msg "INFO" "Project moved to archive and restricted to root-only access."

# 4. Remove all users from the group
if getent group "$PROJECT_NAME" > /dev/null; then
    GROUP_LINE=$(getent group "$PROJECT_NAME")
    # Format: name:passwd:GID:member1,member2,...
    IFS=':' read -r _ _ _ MEMBERS <<< "$GROUP_LINE"
    if [[ -n "$MEMBERS" ]]; then
        IFS=',' read -ra USER_ARRAY <<< "$MEMBERS"
        for user in "${USER_ARRAY[@]}"; do
            if id -u "$user" >/dev/null 2>&1; then
                log_msg "INFO" "Removing user '$user' from group '$PROJECT_NAME'..."
                gpasswd -d "$user" "$PROJECT_NAME" || log_msg "WARN" "Failed to remove user '$user' (might not be a member)."
            else
                log_msg "WARN" "User '$user' does not exist – skipped removal."
            fi
        done
    else
        log_msg "INFO" "No members found in group '$PROJECT_NAME'."
    fi
else
    log_msg "WARN" "Group '$PROJECT_NAME' does not exist – skipping user removal."
fi

# 5. Delete the group
if getent group "$PROJECT_NAME" > /dev/null; then
    log_msg "INFO" "Deleting group '$PROJECT_NAME'..."
    groupdel "$PROJECT_NAME"
    log_msg "INFO" "Group '$PROJECT_NAME' deleted."
else
    log_msg "WARN" "Group '$PROJECT_NAME' already absent."
fi

# 6. Optional compression
if $COMPRESS; then
    ARCHIVE_TAR="${TARGET_DIR}.tar.gz"
    log_msg "INFO" "Compressing archived project to '$ARCHIVE_TAR'..."
    tar -czf "$ARCHIVE_TAR" -C "${ARCHIVE_DIR}" "${PROJECT_NAME}"
    log_msg "INFO" "Compression complete. Removing uncompressed directory..."
    rm -rf "$TARGET_DIR"
    log_msg "INFO" "Uncompressed directory removed."
fi

# 7. Final summary
cat <<EOF

=============================================================
✅  Project '$PROJECT_NAME' archived successfully!

   • Original directory:   $PROJECT_DIR (now moved)
   • Archive location:     $TARGET_DIR
   • Group removed:        $PROJECT_NAME
   • Compression:          $(if $COMPRESS; then echo "yes (${PROJECT_NAME}.tar.gz)"; else echo "no"; fi)
   • Log file:            $LOG_FILE
=============================================================

EOF

exit 0
