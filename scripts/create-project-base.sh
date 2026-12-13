#!/usr/bin/env bash
#
# create-project-base.sh
#
# Create the 'devs' group and a base directory with restricted access for project development.
# This is the foundational setup for all projects created by create-secure-project.
#
#  Usage:
#     create-project-base.sh <base_directory>
#
#  The script must be run as root (or via sudo).
#
#  Author:  Mark Anderson
#  License: MIT
#  Version: 1.0   (2026‑12‑13)

set -euo pipefail
IFS=$'\n\t'

#####################
# Configuration
#####################
LOG_FILE="/var/log/create-secure-project.log"

# Default permissions for the base directory:
#   2 – setgid bit so new files inherit the group
#   7 – owner (root) can rwx
#   7 – group (devs) can rwx
#   0 – others have no access
DIR_MODE="2770"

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
Usage: $(basename "$0") <base_directory>

  <base_directory>   The base directory to create for project development.

The script must be executed as root (or via sudo).

Example:
  sudo $(basename "$0") /opt/projects
EOF
    exit 1
}

#####################
# Main
#####################

# -------------------------------------------------------------------------
# 1. Check we are root
# -------------------------------------------------------------------------
if [[ "$(id -u)" -ne 0 ]]; then
    error_exit "This script must be run as root. Use sudo or become root."
fi

# -------------------------------------------------------------------------
# 2. Parse arguments
# -------------------------------------------------------------------------
if [[ $# -lt 1 ]]; then
    usage
fi

BASE_DIR="$1"

# Validate base directory path (basic validation)
if [[ ! "$BASE_DIR" =~ ^/ ]]; then
    error_exit "Base directory must be an absolute path starting with '/'."
fi

# -------------------------------------------------------------------------
# 3. Create the 'devs' group (if it does not exist)
# -------------------------------------------------------------------------
if getent group "devs" > /dev/null; then
    log_msg "INFO" "Group 'devs' already exists – leaving it untouched."
else
    log_msg "INFO" "Creating group 'devs'..."
    groupadd --system "devs"
    log_msg "INFO" "Group 'devs' created."
fi

# -------------------------------------------------------------------------
# 4. Create the base directory
# -------------------------------------------------------------------------
if [[ -d "$BASE_DIR" ]]; then
    log_msg "INFO" "Directory '$BASE_DIR' already exists – updating permissions."
else
    log_msg "INFO" "Creating base directory '$BASE_DIR'..."
    mkdir -p "$BASE_DIR"
    log_msg "INFO" "Directory '$BASE_DIR' created."
fi

# Set ownership and permissions
chown "root:devs" "$BASE_DIR"
chmod "$DIR_MODE" "$BASE_DIR"
log_msg "INFO" "Base directory '$BASE_DIR' configured with mode $DIR_MODE and group 'devs'."

# -------------------------------------------------------------------------
# 5. Set default ACL for group access
# -------------------------------------------------------------------------
log_msg "INFO" "Setting default ACL so that all new files and directories inherit access for group 'devs'..."
setfacl -dm "g:devs:rwX" "${BASE_DIR}"
log_msg "INFO" "Default ACL set."

# -------------------------------------------------------------------------
# 6. Final summary
# -------------------------------------------------------------------------
cat <<EOF

=============================================================
✅  'devs' group and base directory setup complete!

   • Group:          devs
   • Base directory: $BASE_DIR
   • Permissions:    $DIR_MODE (setgid, owner=root, group=devs)
   • Log file:       $LOG_FILE
=============================================================

EOF

exit 0
