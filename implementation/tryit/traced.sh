#!/bin/bash
# the session pasted with its comments, as a reader pastes it, in the prompt that `one-session.sh … prompt` opens; what each
# paragraph compiled (Julia's --trace-compile). Runs in the stranger's place: again.sh <folder> bash /home/tests/traced.sh
cd ~/trait-julia/session; rm -f decay *.png
awk 'BEGIN{RS=""; } {n++; split($0, l, "\n"); name=""; for(i=1;i<=length(l);i++) if(l[i] !~ /^#/){name=l[i]; break}; if(name != "") printf "#-- %s\n%s\n", substr(name,1,70), $0}' session.jl > /tmp/steps.jl
python3 -I /home/tests/prompt.py --log /tmp/traced.log --tsv /tmp/traced.tsv --trace /tmp/trace.txt /tmp/steps.jl -- ../start --banner=no --trace-compile=/tmp/trace.txt --trace-compile-timing
echo "--- what was compiled when the model had changed"; cat /tmp/traced.log | grep -c . ; cp /tmp/trace.txt /tmp/traced.log ~/; rm /tmp/steps.jl /tmp/trace* 
ls -l decay hist.png fit.png
