# Escape the Cellar design

The game runs from waking in the Cellar to opening the exit gate and seeing the final death count.

## Modules and call flow

The real executable links the following modules with `driver.c` and Carter's `asm_io.asm`. Files under `lanes/` supply separate test entry points and stubs; they are not linked into the game.

| Module | Responsibility |
| --- | --- |
| `escape.asm` | Entry point, status, numbered menu, validated choices, record lookup and remembering the selected name |
| `engine.asm` | String length and byte copying |
| `data.asm` | Eight object records and their static text |
| `puzzle.asm` | Flag checks and changes, object outcomes and vault validation |
| `screens.asm` | Intro, death and victory output |
| `state.asm` | Resettable memory, persistent death count and death/restart routines |

The C driver calls `asm_main` (`_asm_main` in the win32 assembly). Startup zeroes the death count, calls `restart_game()` and shows the intro once. Each turn runs `print_status -> print_menu -> read_choice -> lookup_object -> remember_choice -> use_object`. `OUT_OK`, `OUT_HINT` and `OUT_DEATH` return to the menu. `OUT_WIN` calls `show_victory(get_deaths())` and returns 0 to C. End-of-input at the menu also returns 0.

## Object record offsets

The menu and puzzle routines use the eight 16-byte records between `object_table` and `object_table_end` in `data.asm`. After `read_choice` accepts a number from `1` through `8`, `lookup_object(choice)` computes `object_table + ((choice - 1) << REC_SHIFT)`. The game passes that address to `use_object`. An out-of-range lookup returns a null pointer.

| Byte offset | Size (bytes) | Constant | Field |
| ---: | ---: | --- | --- |
| 0 | 4 | `OBJ_NAME` | Pointer to the null-terminated menu name |
| 4 | 4 | `OBJ_OK` | Pointer to the null-terminated success text |
| 8 | 4 | `OBJ_HINT` | Pointer to the null-terminated hint text |
| 12 | 1 | `OBJ_REQ` | Mask of flags that must all be set before use |
| 13 | 1 | `OBJ_GRANT` | Mask of flags set on success |
| 14 | 1 | `OBJ_TYPE` | `0` normal, `1` combination lock, `2` exit, `3` door (dark corridor menu) |
| 15 | 1 | `OBJ_DANGER` | `0` shows a hint on missing requirements, `1` shows the hint as a doubt and asks: do it anyway (death) or back off |

`REC_SIZE = 16`, `REC_SHIFT = 4` and `OBJ_COUNT = 8`. The first three fields are 32-bit pointers (`dd`); the last four fields are single bytes (`db`). The table is 128 bytes long. The `OBJ` macro emits each row, and a NASM `%if` / `%error` check rejects a size other than `OBJ_COUNT * REC_SIZE`.

The current row values in `data.asm` are:

| Choice | Required mask | Granted mask | Type | Danger |
| ---: | --- | --- | ---: | ---: |
| 1 | `0x00` | `0x01` (lamp) | 0 | 0 |
| 2 | `0x01` | `0x02` (clue A) | 0 | 0 |
| 3 | `0x01` | `0x04` (key) | 0 | 1 |
| 4 | `0x04` | `0x08` (door open) | 0 | 0 |
| 5 | `0x08` | `0x10` (clue B) | 0 | 0 |
| 6 | `0x08` | `0x20` (grate open) | 0 | 0 |
| 7 | `0x32` (grate open, clue A, clue B) | `0x40` (token) | 1 | 0 |
| 8 | `0x40` | `0x00` | 2 | 1 |

## Puzzle flags

`state.asm` owns the block from `game_state` to `game_state_end`. It contains the flags byte, the 32-byte `input_buf`, and four dwords of scratch storage. `game.inc` defines the flag masks. At startup and after a death, `restart_game()` clears the whole block with `cld` and `rep stosb`. The cumulative `death_count` lives outside this block.

The status shows the furthest accessible place. Opening the cell door changes it from Cellar to Corridor. Raising the grate changes it to Vault. Clearing the flags on death restores Cellar.

| Bit | Mask | Constant | Meaning |
| ---: | --- | --- | --- |
| 0 | `0x01` | `LAMP_FLAG` | Lamp found and cellar lit |
| 1 | `0x02` | `CLUE_A_FLAG` | Wall markings read |
| 2 | `0x04` | `KEY_FLAG` | Rusty key taken |
| 3 | `0x08` | `DOOR_OPEN_FLAG` | Cell door unlocked |
| 4 | `0x10` | `CLUE_B_FLAG` | Wall plaque read for the second clue and rule |
| 5 | `0x20` | `GRATE_OPEN_FLAG` | Vault grate opened by the lever |
| 6 | `0x40` | `TOKEN_FLAG` | Exit token taken from the vault |
| 7 | `0x80` | `SPARE_FLAG` | Reserved |

The death lane tests the reset block with both the real screen and a stub. The stub checks the reason and state at screen entry. The driver also checks stack balance, preserved registers, and the direction flag after restart.

The reset block has no padding and occupies exactly 49 bytes:

| Offset from `game_state` | Symbol | Bytes | Purpose |
| ---: | --- | ---: | --- |
| 0 | `flags` | 1 | Item and puzzle progress bits |
| 1 | `input_buf` | 32 | Last selected object's name, zero-terminated |
| 33 | `scratch` | 16 | Four reserved dwords of resettable storage |
| 49 | `game_state_end` | 0 | Exclusive end of the reset range |

`death_count` is a separate four-byte value initialized to zero in `.data`. It is not part of this range. Place is derived from flags rather than stored as another state variable, so clearing progress also restores the displayed Cellar location.

## Puzzle map

| Choice | Object | Requires | Success | Failure |
| ---: | --- | --- | --- | --- |
| 1 | Bed | None | Find the lamp (`LAMP_FLAG`) | None |
| 2 | Wall markings | `LAMP_FLAG` | Read the first clue (`CLUE_A_FLAG`) | Hint |
| 3 | Loose stone | `LAMP_FLAG` | Take the rusty key (`KEY_FLAG`) | Death |
| 4 | Cell door | `KEY_FLAG` | Unlock the door to the corridor (`DOOR_OPEN_FLAG`) | Hint |
| 5 | Wall plaque | `DOOR_OPEN_FLAG` | Read the second clue and rule (`CLUE_B_FLAG`) | Hint |
| 6 | Lever | `DOOR_OPEN_FLAG` | Open the vault grate (`GRATE_OPEN_FLAG`) | Hint |
| 7 | Vault panel | `GRATE_OPEN_FLAG`, `CLUE_A_FLAG`, `CLUE_B_FLAG` | Submit the correct code to get `TOKEN_FLAG` | Hint for missing flags, death for a wrong code |
| 8 | Exit gate | `TOKEN_FLAG` | Escape | Death |

After finding the lamp, either the wall markings or the loose stone can come first. After opening the cell door, the plaque and lever can also be used in either order. Both clues and the open grate are required at the vault panel.

```text
1 Bed -> LAMP ----> 2 Wall markings -> CLUE_A -------------------+
             |                                                |
             +---> 3 Loose stone -> KEY -> 4 Cell door          |
                                              |               |
                                   dark corridor: 1 lamp       |
                                              |               |
                                          DOOR_OPEN            |
                                           /     \             |
                            5 Wall plaque /       \ 6 Lever    |
                                   |                  |       |
                                 CLUE_B           GRATE_OPEN  |
                                   |                  |       |
                                   +------------------+-------+
                                                      |
                                        7 Vault panel + code 10111
                                                      |
                                                    TOKEN
                                                      |
                                                 8 Exit gate
                                                      |
                                                    Victory
```

The three inputs to the vault are required together; the drawing shows dependencies, not a mandatory order for independent actions. An object that has already granted all its flags cannot be used again: `use_object` prints its line from `repeat_texts` in `data.asm` (a `[HINT]` line), returns `OUT_HINT` and changes nothing, so a solved vault does not ask for the code again and a solved stone cannot kill.

The code calculation uses the shared constants `CLUE_A_VALUE = 5`, `CLUE_B_VALUE = 3` and `COMBO_SHIFT = 2`: `5 << 2 = 20` (`10100`), then `10100 XOR 00011 = 10111` (`23`). The player keys it in binary on a panel with `CODE_SLOTS = 5` slots; `game.inc` fails the build if the code does not fit. The clue digits in `data.asm` are generated from those constants with `%defstr`. The full winning input is `1 2 3 4 1 5 6 7 10111 8`; see [the walkthrough](docs/walkthrough.md) for the solution steps.

## Calling convention and routine contracts

Arguments are 32-bit cdecl stack slots, pushed right to left. After the callee establishes an EBP frame, the first argument is at `[ebp+8]`, the second at `[ebp+12]`, and the third at `[ebp+16]`. The caller removes arguments after the call. Unless specified otherwise, `EBX`, `ESI`, `EDI` and `EBP` are preserved; `EAX`, `ECX`, `EDX` and arithmetic flags may change. A routine with no result has no defined return value in EAX. String helpers and restart clear DF before string instructions.

The contracts below describe the current source. They are not a claim of a separate review by every lane owner.

### Engine and input (`escape.asm`, `asm_io.asm`)

| Routine | Inputs | Outputs and effects | Preserved registers |
| --- | --- | --- | --- |
| `asm_main()` | None; called by the C driver | Initializes the run, plays until victory or menu EOF, returns `EAX = 0` | All general registers except EAX |
| `print_status()` | None; reads flags and the death count | Prints a `==========` rule, the accessible place with cumulative deaths, the inventory and a blank line; does not change game state | All general registers except EAX |
| `print_inventory()` | None; reads flags | Prints `Inventory:` and the held items (`Oil lamp`, `Rusty key`, `Bronze token`) separated by commas, or `empty` | All general registers except EAX |
| `print_menu()` | None; reads `object_table` | Prints `[ACTIONS]`, all eight numbered names, three blank lines and the closing `==========` rule | All general registers except EAX |
| `read_choice()` | None; reads standard input | Returns `EAX = 1..8`, or 0 at EOF; prints `GAP_LINES` (3) blank lines after each token, and `[BAD]` and a retry for invalid tokens or choices | EBX, ESI, EDI, EBP |
| `lookup_object(choice)` | One dword menu number | Returns the record address in EAX, or 0 outside `1..8`; performs a bound check before shifting | EBX, ESI, EDI, EBP |
| `remember_choice(record)` | Address of a valid object record | Copies at most 31 name bytes into `input_buf` and writes a zero terminator; no return value | EBX, ESI, EDI, EBP |
| `read_int_checked()` | None; consumes a token from standard input | `EDX = 1` and signed 32-bit value in EAX on success; `EDX = 0` for an invalid token or overflow; `EDX = -1` at EOF. Redirected tokens are echoed | EBX, ESI, EDI, EBP |

### Death and restart (`state.asm`)

| Routine | Inputs | Outputs and effects | Preserved registers |
| --- | --- | --- | --- |
| `restart_game()` | None | Clears all 49 resettable bytes using `cld` + `rep stosb`; keeps `death_count`; prints nothing; returns with DF clear | EBX, ESI, EDI, EBP |
| `die(reason)` | One dword reason: 1 dark stone, 2 gate without token, 3 wrong code, 4 felt around the dark corridor | Calls `show_death` before incrementing the count; resets state, prints `[RESTART]` and wake-up text, then returns; DF is clear | EBX, ESI, EDI, EBP |
| `get_deaths()` | None | Returns `death_count` in EAX without changing state or flags | All other general registers |

### Screens (`screens.asm`)

| Routine | Inputs | Outputs and effects | Preserved registers |
| --- | --- | --- | --- |
| `show_intro()` | None | Prints the opening story; the engine calls it once per run | All general registers |
| `show_death(reason)` | One dword reason | Prints `[DEAD]`, the title, the cause and the loss-of-progress text. Reasons outside `1..4` use generic text; does not change state | All general registers |
| `show_victory(deaths)` | One dword death count | Prints `[WIN] deaths=N` and the closing story; does not change state | All general registers |

The screen routines may change EFLAGS even though they preserve general registers.

## Puzzle routine contracts

The routines in [puzzle.asm](puzzle.asm) take one cdecl dword argument and preserve `EBX`, `ESI`, `EDI`, and `EBP`. The flag routines use the argument's low byte. `use_object` requires a valid record address; menu bounds are checked by `lookup_object` before this call.

| Routine | Result |
| --- | --- |
| `check_prereq(required)` | Returns `1` in `EAX` if all required bits are set, including when `required` is `0`, or `0` otherwise. |
| `grant_flags(mask)` | Sets the selected bits in `flags` with `or`. |
| `clear_flag(mask)` | Clears the selected bits in `flags` with `not` and `and`. |
| `use_object(rec)` | Prints the record's `[OK]` text and grants its flags on `OUT_OK`. If its flags are all granted already, prints its `repeat_texts` line and returns `OUT_HINT` without prompting or dying. An unmet safe prerequisite prints `[HINT]` and returns `OUT_HINT`. A dangerous object (`OBJ_DANGER = 1`) with unmet requirements prints its hint text as a doubt and asks `1. Do it anyway` / `2. Back off`: `1` calls `die(reason)` and returns `OUT_DEATH`, `2` prints a `[HINT]` and returns `OUT_HINT`. Other fatal failures also call `die(reason)` and return `OUT_DEATH`. A successful gate prints `[OK]` and returns `OUT_WIN` without granting flags. The cell door (`TYPE_DOOR`) prints its `[OK]` text and then the `[DARK]` corridor menu: `1` prints the lamp line and grants `DOOR_OPEN_FLAG` (`OUT_OK`), `2` calls `die(DEATH_FEEL)` (`OUT_DEATH`), `3` prints a `[HINT]` and grants nothing (`OUT_HINT`). Anything else prints `[BAD]` and asks again. |
| `binary_code(typed)` | Reads the decimal digits of the typed number as binary digits and returns their value, or `-1` unless it is `0..11111` with only 0s and 1s. Leading zeros are lost, so `010111` counts as `10111`. |
| `check_code(code)` | Returns `1` in `EAX` if the value equals `(CLUE_A_VALUE shl COMBO_SHIFT) xor CLUE_B_VALUE`, or `0` otherwise. |

The outcome values are `OUT_OK = 0`, `OUT_HINT = 1`, `OUT_DEATH = 2` and `OUT_WIN = 3`. Fatal outcomes call `die` before returning. `grant_flags` and `clear_flag` have no return value; other flags remain unchanged. `check_prereq` and `check_code` read state or constants without changing the flags byte. `clear_flag` is exercised by lane tests and is not called on the normal winning route.

The wall markings give `A = 5`, drawn with 2 arrows pointing left (shift left by 2). The plaque gives `B = 3` and tells the player to XOR it with the moved `A`. Once all prerequisites are met, the unsolved panel prompts with `[CODE]` and explains its two buttons (1 and 0) and 5 slots. `binary_code` turns the typed digits into a value and `check_code` compares it with `(5 << 2) XOR 3 = 23` (`10111`) at runtime. A match grants `TOKEN_FLAG`. A token starting with `B` or `b` prints a `[HINT]` and returns `OUT_HINT`, back to the main menu with nothing changed. Anything else that is not 1 to 5 binary digits prints a `[HINT]` and asks again. A wrong binary code calls `die(DEATH_CODE)`. Using the solved panel again prints its repeat line.

## Input and screens

`read_int_checked()` consumes one whitespace-delimited decimal token. On success it returns the signed 32-bit value in `EAX` and `1` in `EDX`. Malformed input or overflow returns `0` in `EDX` and the token's first character in `EAX`, so a caller can accept a letter. End-of-input returns `-1` in `EDX`. At the menu, malformed input or a choice outside `1` through `8` prints `[BAD]` and repeats the prompt. At the panel, `B` steps back to the menu and other malformed input prints a hint and repeats the code prompt. In the dark corridor menu, anything but `1` to `3` prints `[BAD]` and repeats it. End-of-input at the panel or in the corridor returns `OUT_HINT`, and end-of-input at the menu exits the game.

`show_intro()` runs once at startup. Each turn's screen sits between two `==========` rules: a status line, an inventory line, a blank line, the `[ACTIONS]` heading with the eight choices, and three blank lines. On death, `die(reason)` calls `show_death(reason)` to print `[DEAD]` and its cause, increments the counter, clears the state and prints `[RESTART]`. The new count appears on the next status line. A successful exit gate returns `OUT_WIN`. The engine passes `get_deaths()` to `show_victory`, which prints `[WIN] deaths=N` and the closing story.

## String routine contracts

The routines in [engine.asm](engine.asm) are cdecl and preserve `EBX`, `ESI`, `EDI`, and `EBP`. Only `EAX`, `ECX`, `EDX`, and `EFLAGS` change. Each runs `cld` first, because the caller may have left the direction flag set.

| Routine | Result |
| --- | --- |
| `str_len(s)` | Returns in `EAX` the number of bytes before the terminating `0`, found with `repne scasb`. |
| `copy_text(dest, src, len)` | Copies `len` bytes with `rep movsb` and returns `len` in `EAX`. It adds no `0`, and `dest` must not overlap `src`. |

`str_len` needs a readable zero-terminated string. `copy_text` needs readable source and writable destination ranges of at least `len` bytes; it performs no capacity or overlap checks. Both helpers return with DF clear. `remember_choice` supplies the game's capacity bound and terminator.

After each valid menu choice, `remember_choice` in `escape.asm` measures the chosen name with `str_len` and copies it into the 32-byte `input_buf` with `copy_text`. A name longer than 31 bytes is cut, and `input_buf` always ends with a `0`.

## Build and verification

The Makefile assembles each module separately and links them with the 32-bit C driver and I/O routines. On Windows it selects `win32` objects and produces `escape.exe`; the Linux branch selects `elf32`, defines `ELF_TYPE` for C symbol spelling, and links `escape` with `-m32 -no-pie`. See [README.md](README.md) for commands and prerequisites.

`make check` compares the full `escape.input` replay with `escape.expected`. `make test-lanes` checks the four lanes independently. `sh tests/run_tests.sh ./escape.exe` runs the eight marker-based scenarios on Windows (`./escape` on Linux): win, hint-only, open-grate, and five death paths. These are separate checks; `make check` does not invoke the scenario runner. The [test plan](docs/test-plan.md) explains the inputs, expected markers and restart evidence.

Verification on 2026-12-08 used the integrated source at `f040b4c` on Windows, NASM win32, MinGW32 GCC and Git Bash. A forced rebuild passed the full replay, all lane tests and all eight scenarios. This documents the observed Windows run; Linux was not rerun during this documentation update. Completion of presentation materials and a live rehearsal is tracked separately.
