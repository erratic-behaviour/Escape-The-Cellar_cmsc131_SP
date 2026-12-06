# Escape the Cellar design

The game runs from waking in the Cellar to opening the exit gate and seeing the final death count.

## Object record offsets

`obj_table` in [objects.inc](objects.inc) has eight 16-byte records in `OBJ_*` order. The menu accepts `0` to quit and reprompts on choices outside `0` through `8`. For each valid object choice, the engine subtracts one and shifts by `REC_SHIFT`. It passes the resulting record address, `obj_table + (index << REC_SHIFT)`, to `use_object`.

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

The constants in [game.inc](game.inc) define the bits in `flags`, the byte at offset `0` of `game_state`. [state.asm](state.asm) owns the reset block: `flags` (1 byte), `input_buf` (32 bytes), `scratch` (16 bytes), and `gs_place` (1 byte retained for the current status display). `game_state_end` marks its exclusive end. Startup and death clear this block with `rep stosb` and restore the Cellar as the starting place. `death_count` is initialized in `.data` outside the reset block and survives restart. The player sees the death screen and running count, followed by `[RESTART]` and the wake-up text, before the engine resumes its menu loop.

## Death and restart contracts

The routines in `state.asm` use cdecl and preserve `EBX`, `ESI`, `EDI` and `EBP`. Callers remove arguments from the stack.

| Routine | Arguments | Result and effects |
| --- | --- | --- |
| `restart_game()` | None | Clears all resettable state, restores `START_PLACE`, keeps the death count and prints nothing. May change `EAX`, `ECX` and flags; returns with DF clear. |
| `die(reason)` | One dword death reason | Calls `show_death(reason)` before incrementing the count, prints the new count, calls `restart_game()`, prints `[RESTART]` and the wake-up text, then returns. May change `EAX`, `ECX`, `EDX` and flags; returns with DF clear. |
| `get_deaths()` | None | Returns the current count in `EAX`; preserves other registers and flags. Used by the engine's status and victory output. |

`make test-death` links `state.asm` with a test-only `show_death` stub. It checks the entire reset range, counter persistence, two deaths, screen arguments and pre-reset state, direction flag, preserved registers, stack balance and marker order. The real build links `screens.asm` instead of the stub.

## Flag assignments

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

The wall markings give `A = 5`. The plaque gives `B = 3` and tells the player to shift `A` left by two bits, XOR the result with `B`, and enter the decimal result. Once all vault prerequisites are met, `use_object` prints `[CODE]` and reads a number with `read_int`. `check_code` computes `(5 << 2) XOR 3 = 23` at runtime. A match grants `TOKEN_FLAG`. A wrong code calls `die(DEATH_CODE)`.

The main loop handles `OUT_WIN` by printing the victory banner and final death count, then exiting with status `0`.

## String routine contracts

The routines in [engine.asm](engine.asm) are cdecl and preserve `EBX`, `ESI`, `EDI`, and `EBP`. Only `EAX`, `ECX`, `EDX`, and `EFLAGS` change. Each runs `cld` first, because the caller may have left the direction flag set.

| Routine | Result |
| --- | --- |
| `str_len(s)` | Returns in `EAX` the number of bytes before the terminating `0`, found with `repne scasb`. |
| `copy_text(dest, src, len)` | Copies `len` bytes with `rep movsb` and returns `len` in `EAX`. It adds no `0`, and `dest` must not overlap `src`. |

After each valid menu choice, `remember_choice` in `escape.asm` measures the chosen name with `str_len` and copies it into the 32-byte `input_buf` with `copy_text`. A name longer than 31 bytes is cut, and `input_buf` always ends with a `0`.

The *Escape the Cellar* CMSC 131 proposal (pages 3–5) describes the planned puzzle behavior and restart rules.
