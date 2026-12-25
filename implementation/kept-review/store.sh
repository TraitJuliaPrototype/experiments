#!/bin/bash
# store.sh: the image of the checks under another source, another preference, two sessions that write at once, a writer that is killed, and images damaged or of another build
source "$(dirname "$0")/env.sh"; head_of; W=$KRV-work/store-$$; mkdir -p $W/p $W/e; cp -r $PH/pkgs/* $W/p/; export JULIA_LOAD_PATH=@:$W/e:$W/p:@stdlib; OLD=$JULIA_DEPOT_PATH
printf '[extras]\nKrA = "7c1f0a52-0000-4000-8000-0000000009a1"\n' > $W/e/Project.toml
go() { d=$1; shift; JULIA_DEPOT_PATH=$d:$OLD jl $PH/user.jl "$@" 2>&1 | grep -v Warning | cut -c1-500 | head -6; }
C=compiled/v1.13/checks
waits() { for k in $(seq 240); do ls $1/$C/*.so > /dev/null 2>&1 && ! ls $1/$C/writer.p* > /dev/null 2>&1 && return; sleep 0.5; done; echo "no image, or a writer that never ends, in $1: $(ls $1/$C)"; tail -3 $1/$C/writer.log; }
fresh() { rm -rf $W/$1; cp -r $W/d0 $W/$1; }
mkdir $W/d0; go $W/d0 write nothing; waits $W/d0; echo "whole:              $(go $W/d0 across nothing)"
# sources: a function of A's, then of B's; and back
cp -r $W/p $W/p0
for e in 'KrA:bump(x::Int) = x + K:bump(x::Int) = Base.inferencebarrier(x) + K' 'KrA:const K = 3:const K = "3"' 'KrB:n::Int) = string(n, " "\, :n::Int) = string(Base.inferencebarrier(1) + 1, ' 'KrA:@implement Shape Square:@implement Shape Square; @implement Shape Lone'; do
    IFS=: read -r _ <<< ""; q=${e%%:*}; python3 - "$W/p/$q/src/$q.jl" "$e" <<'Y'
import sys
f,e=sys.argv[1:]; s=open(f).read()
table={'bump(x::Int) = x + K':'bump(x::Int) = Base.inferencebarrier(x) + K','const K = 3':'const K = "3"','text(n::Int) = string(n':'text(n::Int) = string(Base.inferencebarrier(1) + 1','@implement Shape Square\n':'@implement Shape Square\narea(s::Bool)::Int = 1\n@implement Shape Bool\n'}
k={'KrA:bump':'bump(x::Int) = x + K','KrA:const':'const K = 3','KrB:n::In':'text(n::Int) = string(n','KrA:@impl':'@implement Shape Square\n'}
for p,o in k.items():
    if e.startswith(p):
        assert o in s; s=s.replace(o,table[o],1)
open(f,'w').write(s)
Y
    fresh d1; echo "source [$e]: $(go $W/d1 across nothing | cut -c1-120)"; rm -rf $W/p; cp -r $W/p0 $W/p; echo "   and back:        $(go $W/d1 across nothing | cut -c1-120)"
done
# a preference that A reads as it is compiled
printf '[KrA]\nchoice = "other"\n' > $W/e/LocalPreferences.toml; fresh d1; echo "a preference:       $(go $W/d1 across nothing | cut -c1-120)"; rm $W/e/LocalPreferences.toml; echo "   and back:        $(go $W/d1 across nothing | cut -c1-120)"
# two sessions write at once
fresh d2; rm -rf $W/d2/$C; for k in 1 2 3 4; do go $W/d2 write nothing > /dev/null & done; wait; waits $W/d2; echo "four at once:       $(go $W/d2 across nothing) $(ls $W/d2/$C | tr '\n' ' ')"
# a writer killed (its lock is taken after a minute, finding 956)
fresh d3; rm -rf $W/d3/$C; go $W/d3 write nothing > /dev/null; for t in $(seq 40); do pgrep -f "write_left.*d3" > /dev/null && break; sleep 0.1; done; sleep 1.5; pkill -9 -f "write_left.*store-$$/d3" && echo "the writer is killed: $(ls $W/d3/$C | tr '\n' ' ')"; echo "after it:           $(go $W/d3 across nothing)"; sleep 65; go $W/d3 write nothing > /dev/null; waits $W/d3; echo "a session later:    $(go $W/d3 across nothing) $(ls $W/d3/$C | tr '\n' ' ')"
# an image cut short; one of another build (its name for this one's)
fresh d4; so=$(ls $W/d4/$C/*.so); truncate -s 100000 $so; echo "cut short:          $(go $W/d4 across nothing)"
fresh d5; ji=$(ls $W/d5/$C/*.ji); truncate -s 5000 $ji; echo "its list cut short: $(go $W/d5 across nothing)"
fresh d6; rm -rf $W/d6/$C; sed -i 's/bump(x::Int) = x + K/bump(x::Int) = Base.inferencebarrier(x) + K/' $W/p/KrA/src/KrA.jl; go $W/d6 write nothing > /dev/null; waits $W/d6; rm -rf $W/p; cp -r $W/p0 $W/p
a=$(ls $W/d6/$C/*.so); b=$(ls $W/d0/$C/*.so); echo "names: $(basename $a) $(basename $b)"
fresh d7; for x in so ji jl built; do cp $W/d6/$C/$(basename $a .so).$x $W/d7/$C/$(basename $b .so).$x 2> /dev/null; done; echo "another build's under this one's name: $(go $W/d7 across nothing)"
rm -rf $W
