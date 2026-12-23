#!/bin/bash
# At the instances the closed check finds clean: what the engine's rules, read there, say. From the members' logs.     bash agree.sh > logs/agree-1.log
cd "$(dirname "$0")/logs"
for p in asis2-containers asis2-toml asis2-stats containers-end toml-end stats-r7; do awk -F'\t' -v p=$p 'function fl(){ if(seen&&cl==0){n++; if(rk)a++; if(dk)d++; if(rk||dk)x++; if(ny&&!rk&&!dk)y++}}
/^I/{fl(); seen=($4 ~ /^closed/); cl=substr($4,8)+0; rk=dk=ny=0} /^E/{if($2=="nomethod"||$2=="branch")rk=1; else if($2=="dispatch")dk=1; else ny=1}
END{fl(); print p": closed-clean "n"; the engine there: a raise "a+0", left to dispatch "d+0", either "x+0", only not yet or an obligation "y+0}' members-$p.log; done
