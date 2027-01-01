#!/bin/bash
# the second session (extra.jl: what the pages say beside the session), typed by the player in a folder that one-session.sh set up:
#   again.sh <its scratch folder> bash /home/tests/extra-run.sh
cd ~/trait-julia/session && ../start --startup-file=no ~/julia-trait-bound/try/play.jl /home/tests/extra.jl ../extra.tsv -- ../start --banner=no
