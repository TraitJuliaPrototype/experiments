#!/bin/bash
# FT-A1 review: the probes, in two jobs.   tools-local/onnode.sh -c 4 -t 1:00:00 -- bash <this> images|sessions|counts
H=$(cd "$(dirname "$0")" && pwd)
case $1 in
  images)   MASKS="11 7 0" bash $H/run.sh r1 q1.jl impl o1 o2
            MASKS="11 0"   bash $H/run.sh r1 q5i.jl impl e-first k-first ;;
  sessions) MASKS="11"     bash $H/run.sh r1 q2.jl tw "direct default" "direct strict" "cand default" "cand strict" "sub default" "sub strict" "family default" "family strict" "abstract default" "abstract strict" "instance default" "instance strict"
            MASKS="11 0"   bash $H/run.sh r1 q5.jl tw
            MASKS="11 0"   bash $H/run.sh r1 q6.jl tw ;;
  counts)   MASKS="11 0"   bash $H/run.sh r1 q4.jl tw load files ;;
esac
# a rerun after the probes' fixes (names bound as constants): the images, then Q5
case $1 in
  rerun) MASKS="11 7 0" bash $H/run.sh r2 q1.jl impl o1 o2
         MASKS="11 0"   bash $H/run.sh r2 q5i.jl impl e-first k-first
         MASKS="11 0"   bash $H/run.sh r2 q5.jl tw ;;
esac
case $1 in
  r3) MASKS="11 0" bash $H/run.sh r3 q5b.jl tw memory callable
      MASKS="11" bash $H/run.sh r3 q1dbg.jl impl
      MASKS="11 0" bash $H/run.sh r3 q5.jl tw
      MASKS="11 0" bash $H/run.sh r3 q5i.jl impl e-first k-first ;;
esac
case $1 in
  q7) MASKS="11 7 0" bash $H/run.sh r1 q7.jl impl promote nopromote ;;
esac
case $1 in
  q3) MASKS="11" bash $H/run.sh r1 q3.jl tw owner-first owner-last names ;;
esac
case $1 in
  q6b) MASKS="11 0" bash $H/run.sh r2 q6.jl tw ;;
esac
