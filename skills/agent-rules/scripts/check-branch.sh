#!/bin/bash
# Static checks on a delivered branch before calling it ready.
# Usage (inside the repo):
#   EXPECTED_AUTHOR="Name Surname <name@example.com>" check-branch.sh <branch> [base] [main-ref]
#   base      the branch it was built on (default: origin/main)
#   main-ref  the developers' main (default: origin/main)
set -u

branch="${1:?usage: check-branch.sh <branch> [base] [main-ref]}"
base="${2:-origin/main}"
main_ref="${3:-origin/main}"
expected="${EXPECTED_AUTHOR:?set EXPECTED_AUTHOR=\"Name Surname <email>\"}"

git rev-parse --verify --quiet "$branch" >/dev/null || { echo "No such branch: $branch"; exit 2; }
git fetch --quiet origin 2>/dev/null

echo "== $branch $(git rev-parse --short "$branch") over $base ($(git rev-list --count "$base..$branch") commits)"

echo
echo "-- Authors and committers"
git log --format='%an <%ae> | %cn <%ce>' "$base..$branch" | sort | uniq -c
others=$(git log --format='%an <%ae>|%cn <%ce>' "$base..$branch" | grep -v -c -F "$expected|$expected")
[ "$others" -eq 0 ] && echo "OK: every commit is $expected" || echo "CHECK: $others commit(s) with another author or committer"

echo
echo "-- Trailers and AI-tool mentions in messages (compare with the repository's and the company's disclosure rules)"
git log --format='--- %h %s%n%b' "$base..$branch" \
  | grep -n -i -E 'co-authored|signed-off-by|generated with|\bAI\b|assistant|claude|codex|chatgpt|copilot|llm' \
  | head -40
echo "(end)"

echo
echo "-- Whitespace"
git diff --check "$base...$branch" >/dev/null && echo "OK: git diff --check clean" || { echo "CHECK: whitespace problems"; git diff --check "$base...$branch" | head -20; }

echo
echo "-- Developers' files touched (exist on $main_ref), +added/-removed"
count=0
while IFS= read -r f; do
  if git cat-file -e "$main_ref:$f" 2>/dev/null; then
    git diff --numstat "$base...$branch" -- "$f" | awk '{printf "  +%s/-%s %s\n", $1, $2, $3}'
    count=$((count + 1))
  fi
done < <(git diff --name-only "$base...$branch")
echo "  ($count developer files; new files: $(git diff --name-only --diff-filter=A "$base...$branch" | wc -l | tr -d ' '))"

echo
echo "-- Merges"
for target in "$base" "$main_ref"; do
  if git merge-tree --write-tree --name-only "$target" "$branch" >/dev/null 2>&1; then
    echo "OK: merges cleanly with $target"
  else
    echo "CONFLICT with $target:"
    git merge-tree --write-tree --name-only "$target" "$branch" | sed -n '2,20p'
  fi
done

echo
echo "-- Remote"
if git ls-remote --exit-code --heads origin "$branch" >/dev/null 2>&1; then
  echo "Pushed: origin/$branch exists"
  gh pr list --head "$branch" --json number,state,isDraft,url 2>/dev/null
else
  echo "Not pushed (local only)"
fi
