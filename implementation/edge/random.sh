#!/bin/bash
# both random tests of an arm.   A=next|edge tools-local/onnode.sh -c 36 -m 160G -t 3:00:00 -- bash <this>
bash "$(dirname "$0")/rand.sh" 200; bash "$(dirname "$0")/randimg.sh" 60
