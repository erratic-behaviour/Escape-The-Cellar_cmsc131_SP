# Escape the Cellar
 
A single-player, text-based escape room written in 32-bit x86 NASM assembly.
 
You wake up locked in a dungeon cellar. Use the objects around you in the right order to escape. A fatal move sends you back to the Cellar and adds to your death count.
 
**Group AssMB** | CMSC 131 Special Topic | University of the Philippines Visayas
Aparicio, Escabarte, Moscoso, Moser, Valentin
 
## Requirements
 
- [NASM](https://www.nasm.us/)
- GCC that can build 32-bit programs (`-m32`)
- Make (`mingw32-make` on Windows, aliased to `make`)
- A POSIX shell and GNU `diff` for `make check` (Git Bash or MSYS2 on Windows)

Use a 32-bit compiler toolchain. On Linux, GCC also needs the 32-bit C development libraries. On Windows, the MinGW32 toolchain must support `gcc -m32`; a 64-bit-only GCC installation cannot link this game.

## Build and run
 
```
make             # build
make run         # build and play
make check       # check the scripted game replay
make test-lanes  # run the content, death, engine and puzzle tests
make clean       # delete build output
```

Choose an object by entering its number from `1` through `8`. Raise the grate and read both clues before entering the vault code. Use the exit token on the gate to win and see your total deaths. To leave early, send end-of-input at an empty prompt (Ctrl+D on Linux, Ctrl+Z then Enter in a Windows console).

`0` is an invalid menu choice, not a quit command. Invalid tokens and choices print `[BAD]` and retry. Death returns to the menu with all progress cleared and the cumulative death count retained.

### Windows (verified setup)

Run from the repository root in Git Bash. With NASM in `C:\Program Files\NASM` and MinGW32 in `C:\msys64\mingw32\bin`, put both on PATH:

```sh
export PATH="/c/Program Files/NASM:/c/msys64/mingw32/bin:$PATH"
mingw32-make SHELL=sh build
mingw32-make SHELL=sh run
```

Adjust those paths for the installed locations. The executable is `escape.exe`. In the commands below, `make` is shorthand for the installed Make command; on this Windows setup, use `mingw32-make SHELL=sh`. Keep the replay/test commands in Git Bash because their recipes use POSIX shell tools. `SHELL=sh` avoids sending those recipes to `cmd.exe`.

### Linux

With NASM, Make and a working `gcc -m32` toolchain on PATH, run `make build` and `make run`. The executable is `escape`. The Makefile chooses `elf32`, defines `ELF_TYPE` for C symbol names, and uses `-no-pie`. The Windows build chooses `win32` automatically; there is no separate format-selection variable.

For the solution rather than build instructions, see the [walkthrough](docs/walkthrough.md).

## Gameplay screenshots

These captures follow one run: a gate death, cleared progress, the vault code prompt, and victory with one recorded death. The [demo script](docs/demo-script.md) gives the input sequence.

### Gate death and restart

Using the exit gate without a token triggers the alarm, increments the death count, and restarts the game.

![Gate death showing the alarm, total deaths of 1, and the restart marker](slides/screenshots/01-gate-death.png)

### Cleared progress

After restart, the place returns to Cellar and the lever is out of reach again. The death count remains 1.

![Cellar status with one death and a hint that the lever is out of reach after restart](slides/screenshots/02-cleared-progress.png)

### Vault code prompt

With both clues and the open grate, the vault asks for the code.

![Vault code prompt after restoring the required progress](slides/screenshots/03-vault-prompt.png)

### Victory

Code `10111` ((5 shl 2) XOR 3 = 23, keyed in binary) opens the vault and grants the token. The exit gate then leads to victory with `[WIN] deaths=1`.

![Vault success and victory output showing one recorded death](slides/screenshots/04-victory.png)

## Files
 
| File | Purpose |
|---|---|
| `escape.asm` | Game loop, menu, input validation and object lookup |
| `puzzle.asm` | Flag operations, object outcomes, and vault code validation |
| `engine.asm` | String routines `str_len` and `copy_text` |
| `game.inc` | Shared flag masks, clue values, record offsets and outcome codes |
| `data.asm` | Eight object records with their menu names, hints and success text |
| `screens.asm` | Opening story, death screens and victory screen |
| `state.asm` | Shared game state, restart and cumulative death count |
| `escape.input` / `escape.expected` | Scripted test input and its expected output |
| `tests/open-grate.input` | Successful route through opening the vault grate |
| `tests/win.input` | Full winning route from a fresh start |
| `lanes/puzzle/` | Isolated tests for the three puzzle cards |
| `lanes/engine/` | Isolated test for the string routines |
| `lanes/content/` | Tests for the object table and screens |
| `lanes/death/` | Tests for the state layout, restart and death count |
| [DESIGN.md](DESIGN.md) | Game state, object layout and puzzle dependencies |
| [docs/test-plan.md](docs/test-plan.md) | Scenario inputs, expected markers, restart checks and bug log template |
| [docs/walkthrough.md](docs/walkthrough.md) | Winning order and worked vault-code explanation |
| `tests/run_tests.sh`, `tests/ref_game.py` | Marker-based scenario runner and Python reference model |
| `Makefile`, `driver.c`, `cdecl.h` | Course build files and C driver |
| `asm_io.asm`, `asm_io.inc`, `print_uint.inc` | Course I/O routines (Paul Carter, see `LICENSE`) |
 
## Testing
 
Run `make test-lanes` from the repository root. To run one lane, use `make test-content`, `make test-death`, `make test-engine` or `make test-puzzle`. The puzzle lane also has individual targets for flags (`test-puzzle1`), object outcomes (`test-puzzle2`) and the vault (`test-puzzle3`).

There are three separate checks:

| Check | Command | What it verifies |
| --- | --- | --- |
| Full transcript | `make check` | Exact game replay, including prompts, echoed input and story text; accepts LF or CRLF |
| Lane tests | `make test-lanes` | Object table/screens, state/restart, string routines, flags, object outcomes and vault checks |
| Scenario suite | `sh tests/run_tests.sh ./escape.exe` (Windows) or `sh tests/run_tests.sh ./escape` (Linux) | Eight input/expected pairs: win, hint, open-grate and five death paths; compares marker lines |

`make check` does not run the other two checks. Build before running the scenario script. On Windows, the complete verification sequence is:

```sh
mingw32-make SHELL=sh -B check test-lanes
sh tests/run_tests.sh ./escape.exe
```

`-B` forces rebuilding from source, avoiding stale object files. This sequence passed on Windows against `f040b4c` on 2026-12-08, with all eight scenarios passing. Linux was not rerun for this documentation update.

`make check` plays the game with `escape.input` and compares the output against `escape.expected`. The replay exercises all eight objects, prerequisite hints, invalid choices and each cause of death before winning. Run `make replay` to see the transcript. In a replay file, put the decimal code after the vault choice. The game exits on a win or at the end of the file.

To replay the full winning route, run `make replay STDIN='< tests/win.input'`.

To replay the route through opening the grate, run `make replay STDIN='< tests/open-grate.input'`. After raising the grate, the status shows `Place: Vault`.

On Windows, for example, use `mingw32-make SHELL=sh replay STDIN='< tests/win.input'`. The scenario files use `.input` and `.expected` extensions. The scenario runner compares only recognized markers, while `escape.expected` holds the full replay transcript. A nonzero program exit fails either comparison.

For setup failures, check that `nasm`, `gcc` and Make resolve to the intended installations. Link errors about incompatible object formats or architecture require a clean rebuild with one consistent toolchain (`make clean`, then `make build`). `make clean` removes game and lane build output, not the source or expected fixtures.
