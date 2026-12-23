cd "$(dirname "$0")/../../../.."; P=wt/w352r-exp/implementation/w352b-review/probe.sh; hostname; ls -l --time-style=+%T wt/w352c-julia/usr/lib/libjulia-internal.so.1.* | tail -1
BUILDS=cand2 bash $P warm stay nouse >/dev/null; export NOPRE=1 BUILDS=cand2
(bash wt/w352r-exp/implementation/w352b-review/gates.sh cand2 wt/w352c-julia n178 n179 n142 n143 n144 n145 n146 n155 n156 n70 n98 n122 n139) &
TH=7 K=8 PAR=4 LINES=3 bash $P cand2-shared threads shared 6 25 & TH=4 K=4 PAR=2 LINES=3 bash $P cand2-shared threads shared 3 25 &
TH=3 K=2 bash $P asked asked again 30 20 & bash $P left left3 call & bash $P stay stay branch & bash $P stay stay precompile & wait
TH=3 K=2 LINES=3 bash $P cand2-first first fail 30 2 0 & TH=2 K=3 bash $P cand2-known known fold 30 5 & TH=2 K=2 bash $P cand2-known known func 30 50 & wait
TH=3 K=4 LINES=4 PAR=4 bash $P cand2-asked-valid asked again 30 3 valid & wait
