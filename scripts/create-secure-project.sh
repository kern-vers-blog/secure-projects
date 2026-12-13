#!/usr/bin/env bash
#
# create-secure-project.sh
#
# Create a protected project directory with a matching group and optional users.
#
#  Usage:
#     create-secure-project.sh <project_name> [user1,user2,...]   # comma list (no spaces)
#     create-secure-project.sh <project_name> user1 user2 ...   # space‑separated list
#
#  The script must be run as root (or via sudo).
#
#  Author:  Mark Anderson
#  License: MIT
#  Version: 1.0   (2026‑12‑12)

set -euo pipefail
IFS=$'\n\t'

#####################
# Configuration
#####################
BASE_DIR="/opt/projects"
SKEL_DIR="/opt/projects/create-secure-project/skel"
LOG_FILE="/var/log/create-secure-project.log"

# Default permissions for the project directory:
#   2 – setgid bit so new files inherit the group
#   7 – owner (root) can rwx
#   7 – group can rwx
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
Usage: $(basename "$0") <project_name> [user1,user2,...] | [user1 user2 ...]

  <project_name>   Name of the project – also the name of the Unix group.
  user1,user2,...  (optional) Comma‑separated list of usernames **without spaces**.
                   You may also supply the users as separate arguments
                   after the project name (space‑separated).

The script must be executed as root (or via sudo).

Example:
  sudo $(basename "$0") myproject alice,bob,carol
  sudo $(basename "$0") myproject alice bob carol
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

PROJECT_NAME="$1"
shift   # remove project name from $@

# Validate project name (must be a valid POSIX group name)
if [[ ! "$PROJECT_NAME" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
    error_exit "Invalid project name '$PROJECT_NAME'. Must start with a letter or '_' and contain only lower‑case letters, digits, '_' or '-'."
fi

# Gather user list (if any)
USER_LIST=()
if [[ $# -gt 0 ]]; then
    if [[ "$1" == *,* ]]; then
        # First argument contains commas → treat as a single comma‑list
        IFS=',' read -ra USER_LIST <<< "$1"
        # If there are more arguments after the comma‑list we ignore them (they would be a mistake)
        if [[ $# -gt 1 ]]; then
            log_msg "WARN" "Extra arguments after comma‑list are ignored."
        fi
    else
        # Space‑separated list – all remaining arguments are usernames
        USER_LIST=("$@")
    fi
fi

# -------------------------------------------------------------------------
# 3. Create the group (if it does not exist)
# -------------------------------------------------------------------------
if getent group "$PROJECT_NAME" > /dev/null; then
    log_msg "INFO" "Group '$PROJECT_NAME' already exists – leaving it untouched."
else
    log_msg "INFO" "Creating group '$PROJECT_NAME'..."
    groupadd --system "$PROJECT_NAME"
    log_msg "INFO" "Group '$PROJECT_NAME' created."
fi

# -------------------------------------------------------------------------
# 4. Create the project directory
# -------------------------------------------------------------------------
PROJECT_DIR="${BASE_DIR}/${PROJECT_NAME}"
if [[ -d "$PROJECT_DIR" ]]; then
    error_exit "Directory '$PROJECT_DIR' already exists. Refusing to overwrite."
fi

log_msg "INFO" "Creating project directory '$PROJECT_DIR'..."
mkdir -p "$PROJECT_DIR"
chmod "$DIR_MODE" "$PROJECT_DIR"
chown "root:${PROJECT_NAME}" "$PROJECT_DIR"
log_msg "INFO" "Project directory created with mode $DIR_MODE and group '${PROJECT_NAME}'."

# -------------------------------------------------------------------------
# 5. Copy the skeleton
# -------------------------------------------------------------------------
if [[ -d "$SKEL_DIR" ]]; then
    log_msg "INFO" "Copying skeleton from '$SKEL_DIR'..."
    cp -a --no-preserve=mode,ownership "${SKEL_DIR}/." "$PROJECT_DIR/"
    log_msg "INFO" "Skeleton copied."
else
    log_msg "WARN" "Skeleton directory '$SKEL_DIR' does not exist – skipping copy."
fi

# -------------------------------------------------------------------------
# 5b. Enforce group‑rw default ACL (optional hardening)
# -------------------------------------------------------------------------
log_msg "INFO" "Setting default ACL so that all new files inherit rw for group '${PROJECT_NAME}'..."
setfacl -dm "g:${PROJECT_NAME}:rwX" "${PROJECT_DIR}"
# Also make sure the existing files get the same ACL
setfacl -R -m "g:${PROJECT_NAME}:rwX" "${PROJECT_DIR}"
log_msg "INFO" "Default ACL set."

# -------------------------------------------------------------------------
# 6. Add users to the group
# -------------------------------------------------------------------------
if [[ ${#USER_LIST[@]} -gt 0 ]]; then
    log_msg "INFO" "Adding users to group '${PROJECT_NAME}': ${USER_LIST[*]}"
    for user in "${USER_LIST[@]}"; do
        if id -u "$user" >/dev/null 2>&1; then
            # usermod -a -G adds without removing existing groups
            usermod -a -G "$PROJECT_NAME" "$user"
            log_msg "INFO" "User '$user' added to group '${PROJECT_NAME}'."
        else
            log_msg "WARN" "User '$user' does not exist – skipped."
        fi
    done
    # Give a friendly reminder
    cat <<EOF

=====================================================================
NOTE:
  Users that were added to the group need to **log out and log back in**
  (or start a new login session) for the new group membership to be
  recognized by the kernel.
=====================================================================

EOF
else
    log_msg "INFO" "No users supplied – group created but no members added."
fi

# -------------------------------------------------------------------------
# 7. Final summary
# -------------------------------------------------------------------------
cat <<EOF

=============================================================
✅  Project '$PROJECT_NAME' created successfully!

   • Group:          $PROJECT_NAME
   • Directory:      $PROJECT_DIR
   • Permissions:    $DIR_MODE (setgid, owner=root, group=$PROJECT_NAME)
   • Skeleton copied from: $SKEL_DIR
   • Users added:    ${USER_LIST[*]:-none}
   • Log file:       $LOG_FILE
=============================================================

EOF

exit 0
