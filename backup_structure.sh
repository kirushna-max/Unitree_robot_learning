#!/usr/bin/env bash

# Backup script for unitree project structure
# To restore, simply extract the tarball.

set -e

BACKUP_FILE="unitree_structure_backup_$(date +%Y%m%d_%H%M%S).tar.gz"
PROJECT_DIR="/home/cuckylinux/Documents/Projects/unitree"

echo "Creating backup of $PROJECT_DIR to $PROJECT_DIR/$BACKUP_FILE..."

# Create a tarball of the project directory excluding the backup file itself and large build artifacts
cd "$PROJECT_DIR"
tar -czf "$BACKUP_FILE" --exclude="$BACKUP_FILE" --exclude=".git" --exclude="build" --exclude="__pycache__" .

echo "Backup complete! To restore, run:"
echo "tar -xzf $BACKUP_FILE -C ."
