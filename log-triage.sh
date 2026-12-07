#!/bin/bash
# log-triage.sh - Counts 4xx/5xx errors, finds the busiest hour, and ranks top IP addresses from an access log.

set -euo pipefail

LOG_FILE="log-triage.log"
TOP_N=3

# Print how to use the tool.
usage() {
    cat <<USAGE
Usage: $(basename "$0") [--help] [--top N] <access_log>

Summarizes an HTTP access log by reporting 4xx/5xx error counts,
the busiest hour, and the top IP addresses.

Options:
  -h, --help    Show this message and exit
  -t, --top N   Number of top IP addresses to display (default: 3)

Exit codes:
  0  Clean run (0 errors found in log)
  1  Missing file, unreadable file, or invalid arguments
  2  Empty log file
  3  Errors (4xx/5xx) found in log
USAGE
}

# Write a timestamped line to the screen and the log file.
log() {
    local level="$1"
    shift
    echo "$(date '+%F %T') [$level] $*" | tee -a "$LOG_FILE"
}

# Log an error, tell the user what to do next, and exit with a specific code.
die() {
    local code="$1"
    local problem="$2"
    local fix="${3:-Run with --help for usage.}"
    log ERROR "$problem" >&2
    echo "  What to do: $fix" >&2
    exit "$code"
}

# Validate that the input file exists, is readable, and is not empty.
check_input() {
    local file="${1:-}"
    [[ -n "$file" ]] || die 1 "No log file provided." "Pass a log file path as the first argument."
    [[ -f "$file" ]] || die 1 "File '$file' does not exist." "Check the path and provide a valid log file."
    [[ -r "$file" ]] || die 1 "Cannot read '$file'." "Check file permissions."
    [[ -s "$file" ]] || die 2 "File '$file' is empty." "Provide a log file that contains entries."
}

# Warn on malformed lines and return the count of 4xx and 5xx status codes.
count_errors() {
    local file="$1"
    local bad_lines
    bad_lines=$(awk '$NF !~ /^[0-9]{3}$/ {c++} END {print c+0}' "$file")
    if [[ "$bad_lines" -gt 0 ]]; then
        log WARN "Skipped $bad_lines malformed line(s) missing a status code." >&2
    fi
    awk '$NF ~ /^[45][0-9]{2}$/ {c++} END {print c+0}' "$file"
}

# Find the hour (HH:00) with the highest number of requests.
busiest_hour() {
    local file="$1"
    awk -F'[:[]' 'NF >= 3 {print $3 ":00"}' "$file" | sort | uniq -c | sort -rn | awk 'NR==1 {print $2}'
}

# Print the top N IP addresses by hit count.
top_talkers() {
    local file="$1"
    local limit="$2"
    awk '{print $1}' "$file" | sort | uniq -c | sort -rn | head -n "$limit" | \
        awk '{print "log-triage: Top IP: " $2 " (" $1 " hits)"}'
}

# Parse command-line flags, validate input, and print the triage summary.
main() {
    local target_file=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -h|--help)
                usage
                exit 0
                ;;
            -t|--top)
                [[ -n "${2:-}" && "${2:-}" =~ ^[1-9][0-9]*$ ]] || \
                    die 1 "Invalid value for --top." "Pass a positive number, like --top 5."
                TOP_N="$2"
                shift 2
                ;;
            -*)
                die 1 "Unknown option '$1'." "Run with --help to see valid options."
                ;;
            *)
                target_file="$1"
                shift
                ;;
        esac
    done

    check_input "$target_file"
    log INFO "Starting log triage on '$target_file'"

    local errors
    local peak
    errors=$(count_errors "$target_file")
    peak=$(busiest_hour "$target_file")

    echo "log-triage: Errors: $errors | Busiest hour: ${peak:-N/A}"
    top_talkers "$target_file" "$TOP_N"

    if [[ "$errors" -gt 0 ]]; then
        log INFO "Finished triage: $errors error(s) found (exiting 3)"
        exit 3
    fi

    log INFO "Finished triage: clean log (exiting 0)"
    exit 0
}

main "$@"