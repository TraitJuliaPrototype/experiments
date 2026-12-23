#!/bin/bash
# one row's text as written with its repair and what each side said: bash show.sh <label> <row>
cd "$(dirname "$0")"; echo "######## $2"; python3 -I - "$2" <<'P'
import sys,re
n=sys.argv[1]
s=open('rows.jl').read()
i=s.find('"%s"'%n); j=s.find('\n(',i); t=s[i:j]
try: print(open('../must-refuse/rows/%s.jl'%n).read().split('raw"""')[1].split('"""')[0].strip())
except FileNotFoundError: pass
print('--', t.strip()[-1200:])
P
for v in bad good; do echo "== $v engine"; grep -a -P "^R\t$2\t$v\tengine\t.*(fault|defin|decl)" logs/rows-$1.log | cut -f5,6,9,12 | cut -c1-260; done
for v in bad good; do echo "== $v other"; grep -a -P "^R\t$2\t$v\tother\t" logs/rows-$1.log | grep -v "	asked	\|elsewhere" | cut -f5-9,12 | cut -c1-230 | head -${N:-6}; done
