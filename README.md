# Automated Backup Utility

A simple but powerful command-line backup tool written in Bash.

This script creates a compressed, timestamped backup of any directory you specify. It is designed to be reliable and easy to use, with built-in error checking and logging.

---

## Features

- **Safe Execution:** Uses a lockfile to prevent multiple instances of the script from running at the same time, avoiding conflicts.
- **Email Notifications:** Can send an alert to your email address if a backup process fails.
- **Automatic Backup Rotation:** Automatically deletes backups older than 7 days to save disk space.
- **Timestamped Archives:** Automatically names backup files with the current date and time (e.g., `MyProject_2025-10-31_17-00-00.tar.gz`), so you never overwrite old backups.
- **Compression:** Uses `tar` and `gzip` to create compressed `.tar.gz` files, saving disk space.
- **Error Handling:** Checks if you provided a directory and if that directory actually exists before running.
- **Robustness:** Verifies that the backup command itself was successful and logs failures accurately.
- **Logging:** Records a history of every successful backup, including the date and the location of the archive file, in `backup.log`.
- **Organized Storage:** Keeps all backup files neatly organized in a single `backups` directory.

---

## Prerequisites

For the email notification feature to function, your system needs a command-line mail utility.

- **Debian/Ubuntu/Kali:** You can install one with `sudo apt-get install mailutils`.

You may also need to configure it to send mail through your email provider (a more advanced topic not covered here).

---

## Code Design

The script is organized into a series of functions for readability, maintainability, and professional structure.

- `main()`: The main controller that orchestrates the entire backup process.
- `run_backup()`: Handles the logic for backing up a single directory.
- `run_rotation()`: Manages the cleanup of old backup files.
- `log_message()` / `send_failure_email()`: Helper functions for logging and notifications.

## How to Use It

This script is now driven by a configuration file, making it much easier to use.

1.  **Edit the Configuration:**
    Open the `backup.conf` file in a text editor. Change the `SOURCE_DIR` to the full path of the directory you want to back up. You can also change the `RETENTION_DAYS` if you wish.

    ```bash
    # Example backup.conf
    # List multiple directories to back up inside the parentheses.
    SOURCE_DIRS=("/home/kali/Documents" "/home/kali/Pictures")
    RETENTION_DAYS=7

    # --- Email Notification Settings ---
    ENABLE_EMAIL_NOTIFICATIONS="true"
    EMAIL_TO="your_email@example.com"
    ```

2.  **Run the Script:**
    Simply execute the script from within the project directory. It requires no arguments.

    ```bash
    ./backup.sh
    ```

3.  **Check the Output:**
    - A new backup of the directory specified in `backup.conf` will be created in the `backups/` folder.
    - The `backup.log` file will be updated with the status.
