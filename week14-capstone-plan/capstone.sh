#!/bin/bash
# capstone.sh - summarize server access logs for errors and top IPs
set -euo pipefail
LOG_FILE="capstone.log"
usage() {
   echo "Usage: ./capstone.sh [--help]"
   echo "Summarizes error counts and top talkers from a log file."
}
log() {
   echo "$(date '+%Y-%m-%d %H:%M:%S') capstone: $*" | tee -a "$LOG_FILE"
}
do_the_work() {
   log "TODO: the real work goes here"
}
case "${1:-}" in
   -h|--help)
      usage
      exit 0
      ;;
esac
log "Start"
do_the_work
log "Done"
