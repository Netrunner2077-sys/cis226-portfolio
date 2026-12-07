# CIS 226 Portfolio
 
Hi, I'm Netrunner2077-sys. This repository holds my best work from CIS 226,
Introduction to Operating Systems and Command-Line Languages, at Southwestern College.
 
## What's here
 
- `weeks-01-07/` - my strongest command-line work from the first seven weeks
- `week08-rehearsal/` - a dress rehearsal of the whole system, from files to I/O
- `week09-networking/` - my Week 9 work: finding whether a problem is the network or the host
- `week10-text-tools/` - my Week 10 work: editing text with vim, sed, and awk
 
## What I've learned so far
 
So far in this course, I have mastered managing multi-user environments and enforcing strict privilege security boundaries using Linux permissions. I have also learned how to automate administrative tasks through cron jobs and securely manage background processes. Additionally, I now know how to properly manipulate input/output streams and track all of my workspace developments using Git version control.
- week11-first-scripts: my first Bash scripts
- week12-decisions: scripts that make decisions
- week13-loops: scripts that repeat, reuse, and report
- week14-capstone-plan: my Capstone plan, written before the code
---

# Capstone: Log Triage Tool (`log-triage.sh`)

Summarizes an HTTP access log by reporting 4xx/5xx error counts, the busiest hour, and the top IP addresses.

## What it does

`log-triage.sh` automates scanning server access logs so a site owner or sysadmin does not have to read hundreds of lines by hand. It validates the input log file, counts 4xx/5xx HTTP errors, finds the busiest hour, ranks the top IP addresses (default 3, or `--top N`), and appends timestamped status lines to `log-triage.log`.

## Requirements

- Linux with Bash (tested in GitHub Codespaces)
- Standard Linux utilities (`awk`, `sort`, `uniq`, `head`, `tee`, `date`, `basename`)
- An existing, non-empty access log file

## How to run

```bash
./log-triage.sh --help
./log-triage.sh [--top N] <access_log>
```

| Option | What it does |
| :--- | :--- |
| `-h, --help` | Shows usage message, exit codes, and exits `0` |
| `-t, --top N` | Sets the number of top IP addresses to display (default: `3`) |

| Exit Code | Meaning |
| :--- | :--- |
| `0` | Clean run (0 errors found in log) |
| `1` | Missing file, unreadable file, or invalid arguments |
| `2` | Empty log file |
| `3` | Errors (4xx/5xx) found in log |

Example:

```bash
./log-triage.sh test_data/access.log
```

## Sample output

Normal run (errors detected, exits `3`):

```text
2026-12-07 23:52:38 [INFO] Starting log triage on 'test_data/access.log'
log-triage: Errors: 3 | Busiest hour: 11:00
log-triage: Top IP: 192.168.1.10 (3 hits)
log-triage: Top IP: 10.0.0.5 (2 hits)
log-triage: Top IP: 172.16.0.4 (1 hits)
2026-12-07 23:52:38 [INFO] Finished triage: 3 error(s) found (exiting 3)
```

What it looks like when something goes wrong (missing file, exits `1`):

```text
2026-12-07 23:52:38 [ERROR] File 'no-such.log' does not exist.
  What to do: Check the path and provide a valid log file.
```

## Logging

Every run appends timestamped lines (`YYYY-MM-DD HH:MM:SS [LEVEL] message`) to `log-triage.log` in the working directory:

```text
2026-12-07 23:52:38 [INFO] Starting log triage on 'test_data/access.log'
2026-12-07 23:52:38 [INFO] Finished triage: 3 error(s) found (exiting 3)
2026-12-07 23:52:38 [ERROR] File 'no-such.log' does not exist.
```

## Files

- `log-triage.sh` - Main log triage script
- `log-triage.log` - Sample timestamped run log
- `test_data/` - Sample log files (`access.log`, `clean.log`, `empty.log`) used for testing
- `README.md` - Portfolio and project documentation

## Author

Netrunner2077-sys - CIS 226, Fall 2026