#!/bin/bash
# backup_dir.sh - Creates a timestamped .tar.gz archive of a target directory and logs the result.

set -euo pipefail

LOG_FILE="backup_dir.log"
BACKUP_DEST="./backups"

# Print how to use the tool.
usage() {
    cat <<USAGE
Usage: $(basename "$0") [--help] <source_directory>

Creates a timestamped compressed backup (.tar.gz) of <source_directory>
inside the $BACKUP_DEST folder and logs the run.

Options:
  -h, --help    Show this message and exit
USAGE
}

# Write a timestamped line to the screen and the log file.
log() {
    local level="$1"
    shift
    echo "$(date '+%F %T') [$level] $*" | tee -a "$LOG_FILE"
}

# Log an error, tell the user what to do next, and stop.
die() {
    local problem="$1"
    local fix="${2:-Run with --help for usage.}"
    log ERROR "$problem" >&2
    echo "  What to do: $fix" >&2
    exit 1
}

# Validate that a readable source directory was provided.
check_input() {
    local target="${1:-}"

    [[ -n "$target" ]] || die "No directory provided." "Pass a directory path as the first argument."
    [[ -e "$target" ]] || die "Path '$target' does not exist." "Check the spelling and provide a valid directory."
    [[ -d "$target" ]] || die "'$target' is not a directory." "Provide a folder path, not a single file."
    [[ -r "$target" ]] || die "Cannot read '$target'." "Check folder permissions or choose a readable directory."
}

# Create the backup destination folder and archive the target directory.
create_backup() {
    local source_dir="$1"
    local clean_name
    local timestamp
    local archive_path

    clean_name=$(basename "$source_dir")
    timestamp=$(date '+%Y%m%d_%H%M%S')
    archive_path="$BACKUP_DEST/${clean_name}_${timestamp}.tar.gz"

    mkdir -p "$BACKUP_DEST"
    log INFO "Archiving '$source_dir' to '$archive_path'..."

    tar -czf "$archive_path" -C "$(dirname "$source_dir")" "$clean_name"

    local file_size
    file_size=$(du -h "$archive_path" | cut -f1)
    log INFO "Backup complete: $archive_path ($file_size)"
}

# Run the tool: handle --help, check the input, then run the backup.
main() {
    case "${1:-}" in
        -h|--help) usage; exit 0 ;;
    esac

    check_input "$@"
    log INFO "Starting backup job"
    create_backup "$1"
    log INFO "Finished backup job"
}

main "$@"