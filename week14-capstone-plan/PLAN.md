# Capstone Plan: Log Triage Tool

## Problem
The Driftwood Books web helper checks server access logs by hand whenever the site slows down. Scanning hundreds of lines takes about 25 minutes, and it is easy to miss error spikes or noisy IP addresses. A small script can count errors, find the busiest hour, and list top talkers in one second.

## What it does
log-triage.sh reads an access log file and prints the total error count (4xx and 5xx codes), the busiest hour, and the top 3 IP addresses. It supports --help and --top N. Sample output:

log-triage: Errors: 4 | Busiest hour: 10:00
log-triage: Top IP: 192.168.1.10 (3 hits)

Exit codes: 0 means a clean run with no errors, 1 means the file is missing, 2 means the file is empty, and 3 means errors were found in the log.

## How it works
Four functions: usage(), log(), count_errors(), and top_talkers(). My spike proved that awk '{print $1}' combined with sort, uniq -c, and sort -rn reliably ranks the top IP addresses from fake log lines. I expect about 75 lines total, reusing set -euo pipefail and exit codes from report-all.sh.

## What can go wrong
If the log file does not exist, print an error to stderr and exit 1. If the file is empty, print an error and exit 2. If a line is malformed without a status code, skip it, log a warning, and keep counting. Every run appends a timestamped line to log-triage.log.

## How I will test it
Run 1: a 6-line fake log with two errors prints the top IPs, logs the run, and exits 3. Run 2: a clean log with only 200 status codes exits 0. Run 3: no-such.log exits 1. Run 4: an empty file exits 2.

## Week 15 schedule
Mon and Tue (3 hours): build usage(), log(), and top_talkers(). Wed (2.5 hours): add count_errors(), busiest hour, and error checks. Thu (1.5 hours): write README with sample output and comments. Fri (1 hour): final tests, second commit, and 60 to 90 second screencast. Cut line: if I run late, drop --top N and keep a fixed top 3.
