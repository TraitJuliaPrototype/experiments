#!/bin/bash
# FT-L (E-587): the bisection's builds one after another in wt/ftl-bisect.
H=$(cd "$(dirname "$0")" && pwd)
for c in ${@:-196b8e344a 27f925b599 e996deb31f}; do bash $H/bisect.sh $c; done
cat $H/logs/bisect.txt
