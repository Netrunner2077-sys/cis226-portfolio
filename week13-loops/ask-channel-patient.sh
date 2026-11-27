#!/bin/bash
# ask-channel-patient.sh - 3 tries, any capitalization
set -euo pipefail
tries=0
while [[ $tries -lt 3 ]]; do
   read -r -p "Which channel (online/shop/market)? " channel
   channel="${channel,,}"
   if ./channel-note.sh "$channel" 2>/dev/null; then
       exit 0
   fi
   tries=$((tries + 1))
   echo "Not a channel. Tries used: $tries of 3."
done
echo "Too many tries. Ask the owner for help." >&2
exit 1
