# Escape the Cellar design

The game runs from waking in the Cellar to opening the exit gate and seeing the final death count.

## Object record offsets

The menu and puzzle routines use the eight 16-byte records between `object_table` and `object_table_end` in `data.asm`. After `read_choice` accepts a number from `1` through `8`, `lookup_object(choice)` computes `object_table + ((choice - 1) << REC_SHIFT)`. The game passes that address to `use_object`. An out-of-range lookup returns a null pointer.

| Byte offset | Size (bytes) | Constant | Field |
| ---: | ---: | --- | --- |
| 0 | 4 | `OBJ_NAME` | Pointer to the null-terminated menu name |
| 4 | 4 | `OBJ_OK` | Pointer to the null-terminated success text |
| 8 | 4 | `OBJ_HINT` | Pointer to the null-terminated hint text |
| 12 | 1 | `OBJ_REQ` | Mask of flags that must all be set before use |
| 13 | 1 | `OBJ_GRANT` | Mask of flags set on success |
| 14 | 1 | `OBJ_TYPE` | `0` normal, `1` combination lock, `2` exit |
| 15 | 1 | `OBJ_DANGER` | `0` shows a hint on missing requirements, `1` triggers death |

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

## Puzzle routine contracts

The routines in [puzzle.asm](puzzle.asm) take one cdecl dword argument and preserve `EBX`, `ESI`, `EDI`, and `EBP`. The flag routines use the argument's low byte.

| Routine | Result |
| --- | --- |
| `check_prereq(required)` | Returns `1` in `EAX` if all required bits are set, including when `required` is `0`, or `0` otherwise. |
| `grant_flags(mask)` | Sets the selected bits in `flags` with `or`. |
| `clear_flag(mask)` | Clears the selected bits in `flags` with `not` and `and`. |
| `use_object(rec)` | Prints the record's `[OK]` text and grants its flags on `OUT_OK`. An unmet safe prerequisite prints `[HINT]` and returns `OUT_HINT`. A fatal failure calls `die(reason)` and returns `OUT_DEATH`. A successful gate prints `[OK]` and returns `OUT_WIN` without granting flags. |
| `check_code(typed)` | Returns `1` in `EAX` if the signed integer equals the result of `(CLUE_A_VALUE shl 2) xor CLUE_B_VALUE`, or `0` otherwise. |

The wall markings give `A = 5`. The plaque gives `B = 3` and tells the player to shift `A` left by two bits and XOR the result with `B`. Once all prerequisites are met, the unsolved panel prompts with `[CODE]`. `check_code` computes `(5 << 2) XOR 3 = 23` at runtime. A match grants `TOKEN_FLAG`. A wrong numeric code calls `die(DEATH_CODE)`. Reusing the solved panel prints its success text immediately.

## Input and screens

`read_int_checked()` consumes one whitespace-delimited decimal token. On success it returns the signed 32-bit value in `EAX` and `1` in `EDX`. Malformed input or overflow returns `0` in `EDX`. End-of-input returns `-1` in `EDX`. At the menu, malformed input or a choice outside `1` through `8` prints `[BAD]` and repeats the prompt. At the panel, malformed input prints a hint and repeats the code prompt. End-of-input at the panel returns `OUT_HINT`, and end-of-input at the menu exits the game.

`show_intro()` runs once at startup. Each turn opens with a status line and a `[MENU]` heading. On death, `die(reason)` calls `show_death(reason)` to print `[DEAD]` and its cause, increments and displays the counter, clears the state and prints `[RESTART]`. A successful exit gate returns `OUT_WIN`. The engine passes `get_deaths()` to `show_victory`, which prints `[WIN] deaths=N` and the closing story.

## String routine contracts

The routines in [engine.asm](engine.asm) are cdecl and preserve `EBX`, `ESI`, `EDI`, and `EBP`. Only `EAX`, `ECX`, `EDX`, and `EFLAGS` change. Each runs `cld` first, because the caller may have left the direction flag set.

| Routine | Result |
| --- | --- |
| `str_len(s)` | Returns in `EAX` the number of bytes before the terminating `0`, found with `repne scasb`. |
| `copy_text(dest, src, len)` | Copies `len` bytes with `rep movsb` and returns `len` in `EAX`. It adds no `0`, and `dest` must not overlap `src`. |

After each valid menu choice, `remember_choice` in `escape.asm` measures the chosen name with `str_len` and copies it into the 32-byte `input_buf` with `copy_text`. A name longer than 31 bytes is cut, and `input_buf` always ends with a `0`.

The *Escape the Cellar* CMSC 131 proposal (pages 3–5) describes the planned puzzle behavior and restart rules.
