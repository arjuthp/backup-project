#!/bin/bash

# === Automated Backup Utility ===
# A professional-grade script to back up multiple directories.

# --- Configuration and Setup ---

# Get the directory where the script is located to make paths portable
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

# Define file and directory paths relative to the script's location
DESTINATION_DIR="$SCRIPT_DIR/backups"
LOG_FILE="$SCRIPT_DIR/backup.log"
CONFIG_FILE="$SCRIPT_DIR/backup.conf"
LOCK_FILE="$SCRIPT_DIR/backup.lock"

# --- Core Functions ---

# Logs a message to the log file with a timestamp.
# Usage: log_message "Your log message here"
log_message() {
  echo "$(date): $1" >> "$LOG_FILE"
}

# Sends an email notification for a failure.
# Usage: send_failure_email "Subject" "Body of the email"
send_failure_email() {
  if [ "$ENABLE_EMAIL_NOTIFICATIONS" = "true" ]; then
    echo "$2" | mail -s "$1" "$EMAIL_TO"
  fi
}

# Performs the backup for a single directory.
# Usage: run_backup "/path/to/source_directory"
run_backup() {
  local SOURCE_DIR="$1"
  echo "---"
  echo "Processing source directory: $SOURCE_DIR"

  # Check if the source directory exists
  if [ ! -d "$SOURCE_DIR" ]; then
    local MSG="Error: Source directory '$SOURCE_DIR' does not exist. Skipping."
    echo "$MSG"
    log_message "$MSG"
    send_failure_email "Backup Failure: Directory Not Found" "$MSG"
    return 1 # Return an error code
  fi

  echo "Starting backup..."
  local BASENAME=$(basename "$SOURCE_DIR")
  local DATE=$(date +%Y-%m-%d_%H-%M-%S)
  local ARCHIVE_FILE="$DESTINATION_DIR/${BASENAME}_${DATE}.tar.gz"

  # The core tar command
  tar -czf "$ARCHIVE_FILE" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"

  # Verify the result and log
  if [ $? -eq 0 ]; then
    local MSG="Backup of '$SOURCE_DIR' created successfully at '$ARCHIVE_FILE'."
    echo "Backup complete. Archive is at $ARCHIVE_FILE"
    log_message "$MSG"
  else
    local MSG="Error: Backup command for '$SOURCE_DIR' failed."
    echo "$MSG"
    log_message "$MSG"
    send_failure_email "Backup Failure: tar Command Failed" "$MSG"
    return 1 # Return an error code
  fi
}

# Performs the cleanup of old backups.
run_rotation() {
  echo "---"
  echo "Applying backup rotation policy (keeping last $RETENTION_DAYS days)..."
  find "$DESTINATION_DIR" -type f -name "*.tar.gz" -mtime +$RETENTION_DAYS -print0 | xargs -r -0 rm
  echo "Rotation complete."
  log_message "Backup rotation applied. Kept last $RETENTION_DAYS days."
}

# --- Main Execution ---

main() {
  # 1. Lockfile Management
  if [ -e "$LOCK_FILE" ]; then
    echo "Error: Another instance of the script is already running."
    log_message "Error: Attempted to run script while another instance was running."
    exit 1
  fi
  touch "$LOCK_FILE"
  # Guarantees the lockfile is removed on any script exit
  trap 'rm -f "$LOCK_FILE"' EXIT

  # 2. Source the configuration file
  if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
  else
    echo "Error: Configuration file not found at '$CONFIG_FILE'"
    log_message "Error: Configuration file not found."
    exit 1
  fi

  # 3. Validate settings from config file
  if [ ${#SOURCE_DIRS[@]} -eq 0 ]; then
    echo "Error: SOURCE_DIRS array is not set in the configuration file."
    log_message "Error: SOURCE_DIRS array is not set in config."
    exit 1
  fi

  echo "Backup script initialized. See log at: $LOG_FILE"
  log_message "--- Backup session started ---"

  # 4. Iterate over the directories and back them up
  for DIR in "${SOURCE_DIRS[@]}"; do
    run_backup "$DIR"
  done

  # 5. Run backup rotation
  run_rotation

  log_message "--- Backup session finished ---"
  echo "---"
  echo "All operations complete."
}

# --- Script Start ---
# This is the command that kicks off the entire script.
main "$@"