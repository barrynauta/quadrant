#!/bin/sh
# Mutation score of QuadrantCore with Muter, in four parallel shards on copies of the package under .build/mutation.
# Usage: tools/mutation.sh <path to muter>. Takes about 20 minutes. Writes reports/mutation.txt
set -eu
here="$(cd "$(dirname "$0")/.." && pwd)"; muter="$1"; base="$here/.build/mutation"
rm -rf "$base"; mkdir -p "$base" "$here/reports"
i=0
for f in $(cd "$here" && ls -S Sources/QuadrantCore/*.swift); do
  echo "/$f" >> "$base/files.$((i % 4))"; i=$((i + 1))
done
for n in 0 1 2 3; do
  p="$base/s$n/pkg"; mkdir -p "$p"
  (cd "$here" && cp -R Sources Tests Package.swift Package.resolved tools "$p/")
  sed -i '' '/testTarget(name: "QuadrantAppTests"/d' "$p/Package.swift"
  printf 'executable: /usr/bin/swift\narguments:\n- test\n- --filter\n- QuadrantCoreTests|FocusCLITests\nexclude:\n- Tests/\n' > "$p/muter.conf.yml"
  (cd "$p" && swift build --build-tests >/dev/null 2>&1
   # shellcheck disable=SC2046
   "$muter" run --skip-coverage --skip-update-check $(sed 's/^/--files-to-mutate /' "$base/files.$n") > "$base/result.$n" 2>&1) &
done
sleep 5; "$here/tools/mutation_watch.sh" > "$base/hung" &
wait
{
  echo "Mutation score of QuadrantCore (Muter; relational operators, side effects, logical connectors, ternaries)"
  grep -h "Of the .* mutants" "$base"/result.* | awk '{ m += $3; k += $NF + 0 } END { printf "Mutants: %d, killed: %d, score: %.1f %%\n", m, k, k * 100 / m }'
  echo; echo "Per file: mutants, score"; grep -hE '^[A-Za-z]+\.swift +[0-9]+ +[0-9]+' "$base"/result.* | sort
  echo; echo "Mutants that survived"; grep -h "survived" "$base"/result.* | sort
} > "$here/reports/mutation.txt"
head -3 "$here/reports/mutation.txt"
