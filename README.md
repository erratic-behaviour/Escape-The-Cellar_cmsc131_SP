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

## Build and run
 
```
make          # build
make run      # build and play
make check    # build, run escape.input, compare with escape.expected
make clean    # delete build output
```

Choices `1` through `8` let you play from searching the bed to opening the exit gate. Raise the grate and read both clues before entering the vault code. Use the exit token on the gate to win and see your total deaths. Enter `0` to quit.

## Files
 
| File | Purpose |
|---|---|
| `escape.asm` | Game engine: main loop, menu, status and victory output |
| `state.asm` | Shared state, death handling, restart and persistent death count |
| `screens.asm` | Intro, death and victory screen routines; death screen connected to `die` |
| `puzzle.asm` | Flag operations, object outcomes, and vault code validation |
| `engine.asm` | String routines `str_len` and `copy_text` |
| `game.inc` | Names for flags, places, objects and the object record layout |
| `objects.inc` | Object records, story text, and hints |
| `escape.input` / `escape.expected` | Scripted test input and its expected output |
| `tests/open-grate.input` | Successful route through opening the vault grate |
| `tests/win.input` | Full winning route from a fresh start |
| `lanes/puzzle/` | Isolated tests for the three puzzle cards |
| `lanes/engine/` | Isolated test for the string routines |
| `lanes/death/` | Isolated state-reset, death-count, marker and cdecl tests |
| [DESIGN.md](DESIGN.md) | Game state, object layout and puzzle dependencies |
| `Makefile`, `driver.c`, `cdecl.h` | Course build files and C driver |
| `asm_io.asm`, `asm_io.inc`, `print_uint.inc` | Course I/O routines (Paul Carter, see `LICENSE`) |
 
## Testing
 
Run `make test-death` to verify the death module without the puzzle engine. The test fills the entire state block, checks that restart clears it while retaining the death counter, and calls two deaths with a screen stub to check argument forwarding, call order, register preservation and `[DEAD]` / `[RESTART]` markers. The stub is never linked into the game.

Run `make -f Makefile -f lanes/puzzle/puzzle.mk test-puzzle` to test all three puzzle cards against the lane stubs. Use `test-puzzle1`, `test-puzzle2`, or `test-puzzle3` to run one card. The lane links the course I/O routines for `dump_mem` and the scripted vault input.

Run `make -f Makefile -f lanes/engine/engine.mk test-engine` to test `str_len` and `copy_text`. A failed check exits with its number.

- `escape.input` contains one number per line. Put the decimal code on the next line when the panel prompts for it. End by winning at the gate or choosing `0` so the engine exits before reaching end of input.
- `escape.expected` contains the full stdout transcript, including prompts, echoed numbers, blank lines and the final newline.

The current pair exercises all eight objects, prerequisite hints, out-of-range choices, and a win after restarting from each of the three deaths. Use `make replay` to review the transcript. `make check` compares the transcript with `diff` and fails on a mismatch or a nonzero game exit. It accepts both LF and CRLF line endings.

To replay the full winning route, run `make replay STDIN='< tests/win.input'`.

To replay the route through opening the grate, run `make replay STDIN='< tests/open-grate.input'`. The script uses choices `1` through `6`, then enters `0` to quit.
