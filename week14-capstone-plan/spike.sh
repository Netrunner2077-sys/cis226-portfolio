#!/bin/bash
# spike.sh - can awk, sort, and uniq find the top 3 busiest IP addresses?
mkdir -p testdata
cat > testdata/access.log <<'EOF'
192.168.1.10 - - [27/Nov/2026:10:01:02] "GET /index.html HTTP/1.1" 200
10.0.0.5 - - [27/Nov/2026:10:02:15] "POST /login HTTP/1.1" 401
192.168.1.10 - - [27/Nov/2026:10:05:30] "GET /books HTTP/1.1" 200
172.16.0.4 - - [27/Nov/2026:11:12:44] "GET /missing HTTP/1.1" 404
192.168.1.10 - - [27/Nov/2026:11:15:00] "GET /about HTTP/1.1" 200
10.0.0.5 - - [27/Nov/2026:11:20:10] "GET /login HTTP/1.1" 500
EOF

awk '{print $1}' testdata/access.log | sort | uniq -c | sort -rn | head -3
