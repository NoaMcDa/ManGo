#!/bin/sh
# Sends your latest island score to the class scoreboard.
#
#   make submit                  uses island-out/score.json
#   scripts/submit-score.sh FILE uses another score file
#
# The scoreboard is the `scoreboard` branch of the staff mango-mission repo.
# Where it is: MANGO_SCOREBOARD_URL, or else your git remote named `upstream`.
# CI runs this for you when staff set SCOREBOARD_TOKEN, so locally you only
# need it when there is no CI runner.
#
# Only score files written by the island count: the board checks their
# signature, so editing the numbers gets your score ignored.
set -eu

score="${1:-island-out/score.json}"
if [ ! -f "$score" ]; then
  echo "submit: $score not found. Run 'make island' first, or download island-out/ from your CI job."
  exit 1
fi

url="${MANGO_SCOREBOARD_URL:-}"
if [ -z "$url" ]; then
  url="$(git remote get-url upstream 2>/dev/null || true)"
fi
if [ -z "$url" ]; then
  echo "submit: where is the scoreboard? Either"
  echo "  git remote add upstream <staff mango-mission URL>"
  echo "or"
  echo "  export MANGO_SCOREBOARD_URL=<staff mango-mission URL>"
  exit 1
fi

field() { sed -n "s/.*\"$1\": *\"\([^\"]*\)\".*/\1/p" "$score" | head -n 1; }
name="$(field name)"
stamp="$(field finished | tr -d ':-')"
if [ -z "$name" ] || [ -z "$stamp" ]; then
  echo "submit: $score does not look like an island score file"
  exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Several trainees may submit at the same moment: retry if the push loses.
try=1
while [ "$try" -le 5 ]; do
  rm -rf "$work/board"
  git clone --quiet --depth 1 --branch scoreboard "$url" "$work/board"
  mkdir -p "$work/board/scores/$name"
  cp "$score" "$work/board/scores/$name/$stamp.json"
  git -C "$work/board" add scores
  if git -C "$work/board" diff --cached --quiet; then
    echo "submit: this score is already on the board"
    exit 0
  fi
  git -C "$work/board" -c user.name="$name" -c user.email="$name@mango.invalid" \
    commit --quiet -m "score: $name $stamp"
  if git -C "$work/board" push --quiet origin scoreboard; then
    echo "🏆 Score sent for $name. Look at the board!"
    exit 0
  fi
  echo "submit: someone pushed at the same time, retrying ($try/5)"
  sleep "$try"
  try=$((try + 1))
done
echo "submit: could not push to the scoreboard. Ask staff if you have access to it."
exit 1
