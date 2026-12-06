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
make             # build
make run         # build and play
make check       # check the scripted game replay
make test-lanes  # run the content, death, engine and puzzle tests
make clean       # delete build output
```

Choose an object by entering its number from `1` through `8`. Raise the grate and read both clues before entering the vault code. Use the exit token on the gate to win and see your total deaths. To leave early, send end-of-input at an empty prompt (Ctrl+D on Linux, Ctrl+Z then Enter in a Windows console).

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
| `Makefile`, `driver.c`, `cdecl.h` | Course build files and C driver |
| `asm_io.asm`, `asm_io.inc`, `print_uint.inc` | Course I/O routines (Paul Carter, see `LICENSE`) |
 
## Testing
 
Run `make test-lanes` from the repository root. To run one lane, use `make test-content`, `make test-death`, `make test-engine` or `make test-puzzle`. The puzzle lane also has individual targets for flags (`test-puzzle1`), object outcomes (`test-puzzle2`) and the vault (`test-puzzle3`).

`make check` plays the game with `escape.input` and compares the output against `escape.expected`. The replay exercises all eight objects, prerequisite hints, invalid choices and each cause of death before winning. Run `make replay` to see the transcript. In a replay file, put the decimal code after the vault choice. The game exits on a win or at the end of the file.

To replay the full winning route, run `make replay STDIN='< tests/win.input'`.

To replay the route through opening the grate, run `make replay STDIN='< tests/open-grate.input'`. After raising the grate, the status shows `Place: Vault`.
