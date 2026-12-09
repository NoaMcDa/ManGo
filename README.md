# 🥭 Operation ManGO scoreboard

This branch holds the class scores. It has no Go code: only score files and
the script that turns them into a web page.

## How scores get here

Every island run writes `island-out/score.json`: your name, and for each
chapter whether it passed, how long it took, how many mangoes were saved and
(chapter 4) the peak memory. The island signs the file, so a hand-edited score
is ignored by the board.

- **With a CI runner:** the `scoreboard` job in your pipeline sends it for you
  (staff set `SCOREBOARD_TOKEN` once for the whole group).
- **Without a runner:** run `make island` and then `make submit`.

Each score lands in `scores/<name>/<time>.json`. Nobody edits files here by
hand.

## How the board is shown

`island board` reads every score and writes one self-contained `index.html`
(no internet needed, refreshes itself every minute):

- **Room screen:** a staff laptop runs `scripts/board-screen.sh`, which pulls
  this branch every minute, rebuilds the page and keeps it open full screen.
- **GitLab Pages (optional):** if Pages is enabled, the `pages` job below
  publishes the same page at the project's Pages URL on every new score.

## Ranking

1. Most chapters cleared, counted in order from chapter 1.
2. Then the lowest total time (your best passing time per chapter, added up).

Records: first to clear each chapter, fastest harvest (chapter 3), fastest
tsunami recovery (chapter 6), lowest memory on the DNA map (chapter 4).
