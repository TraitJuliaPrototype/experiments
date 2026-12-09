#!/bin/bash
# E-568: run a binary with stdout and stderr at a terminal (script), a file and a pipe; print what each wrote.
#   run.sh <binary>
b=$1; t=$(mktemp -d)
echo "== file";   "$b" > $t/out 2> $t/err; echo "exit $?"; echo "stdout: $(cat $t/out | tr '\n' '|')  stderr: $(cat $t/err | tr '\n' '|')"
echo "== pipe";   { "$b" 2>&1 1>&3 | cat > $t/err2; } 3>&1 | cat > $t/out2; echo "stdout: $(cat $t/out2 | tr '\n' '|')  stderr: $(cat $t/err2 | tr '\n' '|')"
echo "== terminal"; script -qec "$b" /dev/null > $t/tty 2>&1; echo "exit $?"; echo "both: $(cat $t/tty | tr -d '\r' | tr '\n' '|')"
rm -rf $t
