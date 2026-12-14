# Content playtest (CONTENT 2, last checklist item)

The last CONTENT 2 item asks for a teammate to read the wording, but someone outside the group is a better test, because they have never seen the puzzle. Either way, the goal is to check that the in-game text is enough to escape. The tester must never see `docs/walkthrough.md`, `data.asm` or the Trello board.

## Run it

1. Build the game: `make`.
2. Give the tester the keyboard and start `./escape.exe` (or `make run`).
3. Say only this: "You're locked in a cellar. Type a number to use an object. Find your way out."
4. Watch and take notes. Don't help, point, or answer questions about the puzzle. If they ask, say "the game has everything you need".
5. Stop when they win, or after 15 minutes.

If no computer is free, play it on paper. You run the game, the tester says a number, and you read out exactly what the game prints.

## Record

| Question | Answer |
| --- | --- |
| Tester (first name only) | |
| Date | |
| Did they escape? | yes / no |
| Deaths before escaping | |
| Did they work out the code 10111 themselves? | yes / no |
| Time taken | |
| Where did they get stuck, and what did they try? | |
| Which text confused them? (object, hint or success text) | |
| What did they say about the plaque rule? | |

## Pass

It passes if they work out the code 10111 from the plaque and the markings without help. Dying along the way is fine, because the four deaths are part of the design.

If it fails, note which text misled them, reword that string in `data.asm` (keep the `[OK]` / `[HINT]` prefixes), update the two clue lines in `lanes/content/table.expected` if you change a clue text, and run `make test-content`.

When it passes, tick "Playtest the wording" on the CONTENT 2 card.
