#!/usr/bin/env bash
# Writes docs/_data/last_modified.json: page file -> date (YYYY-MM-DD) of the
# last commit that changed it. Runs before `jekyll build` on Vercel.
# A shallow clone gives wrong dates, so if history cannot be deepened the file
# is left empty and the layout shows no date rather than a wrong one.
# 페이지 파일별 마지막 커밋 날짜를 docs/_data/last_modified.json 에 쓴다.
# 얕은 클론은 날짜가 틀리므로, 기록을 늘릴 수 없으면 빈 파일을 남겨
# 레이아웃이 틀린 날짜 대신 아무것도 표시하지 않게 한다.
set -u
cd "$(dirname "$0")/.." || exit 0
out=_data/last_modified.json
mkdir -p _data
echo '{}' > "$out"

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "last-modified: no git repository; dates omitted" >&2
  exit 0
fi
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  git fetch --quiet --unshallow 2>/dev/null \
    || git fetch --quiet --unshallow https://github.com/litkhai/runpod-hols.git 2>/dev/null \
    || true
fi
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  echo "last-modified: shallow clone could not be deepened; dates omitted" >&2
  exit 0
fi

{
  echo '{'
  sep=''
  for f in *.md; do
    d=$(git log -1 --format=%cs -- "$f")
    [ -n "$d" ] || continue
    printf '%s  "%s": "%s"' "$sep" "$f" "$d"
    sep=$',\n'
  done
  printf '\n}\n'
} > "$out"
echo "last-modified: $(grep -c '": "' "$out") pages dated" >&2
