#!/bin/bash
# ne7: finding 354's two rows (rows-dbg/) with the bounds engine and with the present check. One job.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -m 24G -- bash wt/ne7-exp/implementation/ne7/dbgrows.sh <label>
H=$(cd "$(dirname "$0")" && pwd)
ROWS=$H/rows-dbg bash $H/rows.sh dbg-$1
ROWS=$H/rows-dbg SETTING=off bash $H/rows.sh dbg-present-$1
