#!/bin/sh
# Ends a mutated test run that hangs for more than 90 s; Muter then counts the mutant as killed (a timeout).
# Only processes of the copies under .build/mutation are touched. Stops when no Muter runs.
n=0; while [ $n -lt 60 ] && ! pgrep -f "Release/muter run --skip-coverage" >/dev/null; do sleep 5; n=$((n + 1)); done
while pgrep -f "Release/muter run --skip-coverage" >/dev/null; do
  ps -axo pid=,etime=,command= | grep "swiftpm-testing-helper" | grep "/.build/mutation/" | grep -v grep | while read -r pid time _; do
    s=$(echo "$time" | awk -F: '{ n = 0; for (i = 1; i <= NF; i++) n = n * 60 + $i; print n }')
    [ "$s" -gt 90 ] && kill "$pid" && echo "hung, ended: $pid"
  done
  sleep 5
done
