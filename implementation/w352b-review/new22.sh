cd "$(dirname "$0")/../../../.."; O=wt/w352r-exp/implementation/w352b-review; hostname
bash $O/gates.sh final wt/w352c-julia n24 n70 n91 n92 n92b n98 n122 n139 n140 n142 n143 n144 n145 n146 n155 n156 n157 n158 n178 n179
NOPRE=1 BUILDS="next fix final" bash $O/probe.sh refl-final refl2
