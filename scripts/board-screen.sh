#!/bin/sh
# Shows the scoreboard on a screen in the training room.
#
#   scripts/board-screen.sh            (run from a clone of this branch)
#
# Every minute it pulls new scores and rebuilds board/index.html with the
# island from the CI image. Open board/index.html in a browser, full screen
# (F11): the page reloads itself, so nobody has to touch it.
set -eu
image="${MANGO_CI_IMAGE:-mango-ci:1.0}"
mkdir -p board
echo "Open $(pwd)/board/index.html in a browser and press F11."
while true; do
  git pull --quiet --rebase origin scoreboard || echo "board: pull failed, showing old scores"
  docker run --rm --network none --user "$(id -u):$(id -g)" -v "$(pwd)":/b -w /b "$image" \
    island board --scores scores --out board/index.html --refresh 30 >/dev/null
  sleep 60
done
