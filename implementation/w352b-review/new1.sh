P=wt/w352r-exp/implementation/w352b-review/probe.sh
export NOPRE=1
for w in eop g interp same; do bash $P left left $w & done
TH=2 bash $P asked asked again 1500 & TH=2 bash $P asked asked first 1500 &
wait
