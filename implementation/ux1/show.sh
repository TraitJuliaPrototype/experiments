#!/bin/bash
# show.sh <log> [from-pattern]: a session's log without the paste's echo
sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g' "$1" | tr -d '\r' | sed 's/^julia> julia> julia>.*julia> /julia> /; s/^julia> julia> julia> /~ /' | { [ -n "${2:-}" ] && sed -n "/$2/,\$p" || cat; } | cut -c1-${W:-500}
