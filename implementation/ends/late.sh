#!/bin/bash
# the sweep in a session and across images, one after the other.   A=base|stage tools-local/onnode.sh -c 32 -m 150G -t 4:00:00 -- late.sh
H=$(dirname "$0"); $H/sweep.sh; $H/images.sh
