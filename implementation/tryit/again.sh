#!/bin/bash
# another command in the place where stranger.sh ran:  again.sh <its scratch folder> <command>     (this folder is /home/tests there)
X=$1; shift; H=$(cd "$(dirname "$0")" && pwd); ulimit -c 0
echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), ${SLURM_CPUS_PER_TASK:-?} cores, $(date -Is)"
exec env -i bwrap --dev-bind / / --tmpfs /p --tmpfs /home --bind "$X/home" /home/visitor --ro-bind "$H" /home/tests --bind "$X/tmp" /tmp --die-with-parent --unshare-net \
   --setenv HOME /home/visitor --setenv PATH /usr/bin:/bin --setenv TERM xterm bash -c "cd ~; $*" 2>&1
