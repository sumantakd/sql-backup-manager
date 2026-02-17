#!/bin/bash

# --- CONFIGURATION ---
# Check if user provided a database name
if [ -z "$1" ]; then
    echo "Usage: ./backup.sh <database_name>"
    echo "Example: ./backup.sh sakila"
    exit 1
fi

DB_NAME="$1"
DB_USER="root"             # Your MySQL user
# --- CONFIGURATION ---
# Load password from .env file
if [ -f .env ]; then
    source .env
else
    echo "Error: .env file not found!"
    exit 1
fi

DB_USER="root"
# DB_PASS is now loaded from the .env file automatically

# Get current date for the filename (Example: 2026-02-17_12-00)
DATE=$(date +%F_%H-%M)
BACKUP_DIR="backups"
FILENAME="$BACKUP_DIR/$DB_NAME-$DATE.sql"

# --- START SCRIPT ---
echo "--------------------------------------"
echo "Starting backup for: $DB_NAME"
echo "Timestamp: $DATE"

# 1. Create the backup folder if it doesn't exist
# -p means 'no error if existing, make parent directories as needed'
mkdir -p "$BACKUP_DIR"

# 2. Run the backup command
# 2>/dev/null hides the "Using password" warning for cleaner output
mysqldump -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" > "$FILENAME" 2>/dev/null

# 3. Check if it worked (Exit Code $?)
if [ $? -eq 0 ]; then
    echo "✅ SUCCESS: Backup created successfully!"
    echo "📂 Location: $FILENAME"
    
    # Show file size
    SIZE=$(du -h "$FILENAME" | awk '{print $1}')
    echo "💾 Size: $SIZE"
else
    echo "❌ FAILURE: Backup failed."
    echo "Check your password or database name."
fi
echo "--------------------------------------"
