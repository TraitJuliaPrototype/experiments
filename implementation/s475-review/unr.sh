source "$(dirname "$0")/env.sh"
for b in vanilla base fix; do use $b; for k in typetv rec all ua; do [ $b$k = vanillaall ] && continue; echo "== $b $k"; $J --startup-file=no $H/prog/unr.jl $k 2>&1 | grep -v ' at ' | head -${N:-14} | cut -c1-200; done; done > $H/logs/unr.log
