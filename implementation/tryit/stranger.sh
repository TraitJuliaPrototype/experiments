#!/bin/bash
# try/one-session.sh as a stranger runs it: an empty home folder, an empty environment (HOME, PATH, TERM), and no workspace:
# /p/projects, /home, /p/tmp and /tmp are empty in the command's own mount namespace, but for the clone of the design repository
# and the archive, which a local address stands for (the compute nodes have no network).
#   tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- <this> <archive> <scratch folder, new> [commands to run instead of the one command]
set -u; A=$1; X=$2; shift 2
[ -e "$X" ] && { echo "$X exists"; exit 1; }
R=/p/projects/coen/julia-trait-bound; ulimit -c 0
mkdir -p "$X/home" "$X/dl" "$X/tmp"; ln "$A" "$X/dl/" 2>/dev/null || cp "$A" "$X/dl/"
git clone -q --depth 1 -b tryit "file://$R/.git" "$X/home/julia-trait-bound"
CMD=${*:-julia-trait-bound/try/one-session.sh ~/trait-julia}
printf '$ %s\n' "$CMD" > "$X/home/.cmd"
cat > "$X/home/.run" <<S
cd ~; git -C julia-trait-bound log --format='the clone: %h' -1; cat ~/.cmd; rm ~/.run ~/.cmd
t=\$(date +%s.%N)
$CMD
echo "exit \$?, \$(echo "\$(date +%s.%N) - \$t" | bc) s in all"
echo "--- what the home folder holds"; find . -maxdepth 1 | sort; echo "--- what the folder holds"; du -sh trait-julia; du -sh trait-julia/* 2> /dev/null; echo "--- /tmp"; ls -A /tmp; echo "--- the session's folder"; ls -l trait-julia/session 2> /dev/null
S
echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), ${SLURM_CPUS_PER_TASK:-?} cores, $(date -Is)"
exec env -i bwrap --dev-bind / / --tmpfs /p --tmpfs /home --bind "$X/home" /home/visitor --ro-bind "$X/dl" /home/dl --bind "$X/tmp" /tmp --die-with-parent --unshare-net \
   --setenv HOME /home/visitor --setenv PATH /usr/bin:/bin --setenv TERM xterm ${EXTRA:-} --setenv URL "file:///home/dl/$(basename "$A")" bash /home/visitor/.run 2>&1
