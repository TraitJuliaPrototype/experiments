#!/bin/bash
# m305 (W-196, E-628): the member checks' reports in a log (JULIA_MEMBER_CHECKS_REPORT=1, one line per process at its
# exit), summed: member checks in N processes: by the queue, at dispatch; passed, failed; uses left past the bound.
#     bash counts.sh <log>
awk '/^member checks: by the queue/ { n++; gsub(/[,;]/, ""); q += $6; d += $9; p += $11; f += $13; l += $19 }
     END { printf "member checks in %d processes: by the queue %d, at dispatch %d; passed %d, failed %d; uses left past the bound %d\n", n, q, d, p, f, l }' "$1"
