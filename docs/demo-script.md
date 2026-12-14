# Escape the Cellar: presentation and live demo

This script demonstrates a death after earning progress, proves that restart cleared that progress, and finishes with one recorded death. It uses the integrated game and the fixed input in [demo.input](demo.input), following the existing `death2` scenario. The presentation covers the supplied CMSC 131 lessons 1-12 and 15; [the lesson map](../slides/lesson-map.md) gives the exact PDF pages and code symbols.

## Preparation

Use a terminal in the repository root. On Windows, open Git Bash and make sure NASM and the MinGW32 compiler are on PATH. For the project's verified installation locations:

```sh
export PATH="/c/Program Files/NASM:/c/msys64/mingw32/bin:$PATH"
mingw32-make SHELL=sh -B check test-lanes
sh tests/run_tests.sh ./escape.exe
```

Expect a passing replay, all lane tests, and `8 passed, 0 failed`. On Linux, use `make` in place of `mingw32-make SHELL=sh` and `./escape` in place of `./escape.exe`.

Use a readable font, about 20-24 points, and a large terminal window. Close unrelated windows before presenting. Keep the deck and the code files available, and run the game once before the actual presentation. The suggested speaking times below are a rehearsal plan, not a course-imposed time limit.

## Suggested presenter handoffs

| Slides | Presenter | Main point |
| --- | --- | --- |
| 1-2 | Aparicio, with a short group introduction | Game goal and one valid route |
| 3 | Moser | Byte-sized progress flags and number representation |
| 4-5 | Aparicio and Moser | Build pipeline, input validation and decisions |
| 6-7 | Moser | Vault calculation and mask operations |
| 8-9 | Aparicio and Valentin | Stack contracts and local frames |
| 10 | Escabarte | Record offsets and array indexing |
| 11 | Aparicio and Valentin | Scan, copy and clear instructions |
| 12 | Valentin | State ownership, death count and restart |
| 13 | Moscoso | Test evidence and restart checks |
| 14 | Valentin operates; each owner explains their part | Death-then-win demo |
| 15 | All members | Discuss an actual design or integration lesson |
| 16-17 | Reference during questions | Complete lesson-to-code coverage |

Agree these handoffs with the group. Escabarte's existing [content demo notes](../lanes/content/demo-notes.md) remain the detailed reference for the table and screen explanation. The appendix can stay out of the main spoken sequence unless the audience asks about a lesson.

## Fixed replay (backup or rehearsal)

Run this in Git Bash from the repository root:

```sh
mingw32-make SHELL=sh replay STDIN='< docs/demo.input'
```

The full sequence is:

```text
1 2 3 4 1 5 6 8 1 2 6 1 2 3 4 1 5 6 7 10111 8
```

The game prints the entire replay immediately. For a live explanation with pauses or for screenshots, use the interactive sequence below. Do not restart the program between death and victory: the same process must retain the death count.

## Interactive demo (about 3 minutes)

Start a fresh run:

```sh
./escape.exe
```

Enter each number at the game prompt, pressing Enter after each number. These inputs belong to the game, not the shell.

| Stage | Inputs | What to show | Suggested narration |
| --- | --- | --- | --- |
| Earn progress | `1`, `2`, `3`, `4`, `1` (lamp in the dark corridor), `5`, `6` | Lamp, clue A, key, open door, clue B and open grate; status reaches Vault | "The flags record everything earned so far. Each object's required mask decides whether it can work." |
| Deliberate death | `8`, then `1` (do it anyway) | `[DEAD]`, the gate/alarm cause, `[RESTART]`, then Cellar status | "We reached the grate, but have no token. The gate is dangerous, so use_object calls die with reason 2." |
| Prove the lamp was cleared | `2` | `[HINT]` explaining that the markings are too dark | "The markings worked before death. They now give a hint because the lamp flag was cleared." |
| Prove the door was cleared | `6` | `[HINT]` explaining that the lever is out of reach | "The open-door flag is gone too. The counter is still one because it lives outside the reset block." |
| Rebuild progress | `1`, `2`, `3`, `4`, `1`, `5`, `6` | The clues show 5 and 3 again | "Independent steps can swap, but the vault needs the open grate and both clues together." |
| Open the vault | `7`, pause, then `10111` | `[CODE]` prompt with the two-button, 5-slot hint, then vault success | "The two arrows say shift 5 left by two: 20. XOR with three gives 23, and the panel only has 1 and 0 buttons, so we key 10111. check_code does the shl and xor at runtime." |
| Escape | `8` | Gate success and `[WIN] deaths=1` | "The token unlocks the gate. The program exits normally and shows the one death from this same run." |

`0` is invalid input, not Quit. If the demo goes off track, finish or stop the run and start again from the first stage. End-of-input at the menu exits cleanly. Never describe a fresh process's zero counter as proof that the death counter survived a restart.

## Explain the death implementation (about 1 minute)

Show [state.asm](../state.asm), then point to these details:

1. `flags`, `input_buf` and `scratch` occupy 49 bytes between `game_state` and `game_state_end`.
2. `restart_game` clears that range with `cld` and `rep stosb`. EDI points to the destination, ECX counts bytes and AL contains zero.
3. `death_count` sits outside the range in `.data`. `die` increments it after showing the cause.
4. `die` forwards its reason with `push dword [ebp+8]`, calls `show_death`, and removes the argument with `add esp, 4`.
5. The routine returns to `use_object`, which returns `OUT_DEATH`. The engine continues at the menu in the same process.

For questions about register or stack safety, run `mingw32-make SHELL=sh test-death`. Its real-screen and stub drivers verify reset behavior. The automated memory checks, rather than screenshots alone, prove that the buffer and scratch bytes also clear.

## Capture the real game screenshots

Create `slides/screenshots/` for the PNG files. Use the interactive run above so each checkpoint stays visible until the next input. On Windows, use Snipping Tool or Win+Shift+S, select the terminal content, and save as PNG. Keep the same terminal font and crop width across captures. Avoid unrelated desktop content. Do not recreate terminal output in an editor or present text excerpts as screenshots.

| Filename | Pause after | Capture must include | Use in presentation |
| --- | --- | --- | --- |
| `01-gate-death.png` | First `8`, before entering the next `2` | `[DEAD]`, gate/alarm reason, `[RESTART]`, and fresh Cellar status if it fits | Slide 12 or an added evidence slide |
| `02-cleared-progress.png` | The following `2`; optionally also capture after `6` | The dark-markings `[HINT]` and `Deaths: 1`; keep the preceding restart in view when practical | Slide 14, alongside the death capture |
| `03-vault-prompt.png` | After replaying `1` through `6`, enter `7` and pause before `10111` | `[CODE]` panel prompt with the 1/0 buttons and 5 slots and the current turn; capture clue outputs separately if they have scrolled away | Slide 6 or an added evidence slide |
| `04-victory.png` | After `10111`, then final `8` | Gate success, `[WIN] deaths=1` and the closing story | Slide 14 or an added closing evidence slide |
| `05-tests.png` (optional) | After running the eight scenarios | All scenario PASS lines and `8 passed, 0 failed` | Slide 13 |

If text scrolls off-screen, scroll back before snipping. Keep the death cause and restart marker together instead of shrinking the text until it is unreadable. Two readable images are better than one tiny full transcript. A screenshot of a hint proves a gameplay consequence, while lane tests provide byte-level reset evidence.

The current deck uses editable diagrams and a labelled output excerpt, not screenshot placeholders. Once real captures exist, add one evidence slide after slide 14, or replace that slide's output excerpt with the victory PNG. Keep the explanation of the reset check visible. Export the deck to PowerPoint through the presentation's export/download control and save the `.pptx` under `slides/` for the repository submission.

## Completion checklist

- [ ] Every presenter has reviewed their slide notes and code symbols.
- [ ] The group has rehearsed the fixed input sequence on the presentation machine.
- [ ] Screenshots show a real run, and the same run ends with `[WIN] deaths=1`.
- [ ] The exported PowerPoint opens correctly on the presentation machine.
- [ ] Personal reflections on slide 15 match what the group actually learned.

The replay was executed against source `a69f498` on Windows on 2026-12-08. It produced one gate death, both restart hints and a win with one death. A successful automated replay does not replace the group's live rehearsal.
