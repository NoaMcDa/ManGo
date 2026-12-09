# 🥭 Operation ManGO scoreboard

This branch holds the class scores. It has no Go code: only score files and
the script that turns them into a web page.

## How scores get here

Every island run writes `island-out/score.json`: your name, and for each
chapter whether it passed and the measured results the board compares. The island signs the file, so a hand-edited score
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

The board compares results, not who finished first. Each passing chapter is
worth up to 100 points for its measured result (ch1 delivery lag, ch2 storm
recovery lag, ch3 files/s, ch4 MB/s and memory, ch5 storage per unique byte,
ch6 tsunami recovery lag, ch7 image size). The best result in the class gets
100, others in proportion. A trainee's best passing run per chapter counts.
"Best results" shows the top three in every category.
