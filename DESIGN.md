# Escape the Cellar design

The current build plays through opening the vault grate. The table also holds the planned vault panel and exit gate.

## Object record offsets

`obj_table` in [objects.inc](objects.inc) has eight 16-byte records in `OBJ_*` order. The menu uses the first six records, accepts `0` to quit, and reprompts on choices outside `0` through `6`. For each object choice, the engine subtracts one, checks the zero-based index, and uses `shl` by `REC_SHIFT` to get the record address as `obj_table + (index << REC_SHIFT)`.

| Byte offset | Size (bytes) | Constant | Field |
| ---: | ---: | --- | --- |
| 0 | 4 | `REC_NAME` | Pointer to the null-terminated menu name |
| 4 | 4 | `REC_SUCCESS` | Pointer to the null-terminated success text |
| 8 | 4 | `REC_FAIL` | Pointer to the null-terminated failure text |
| 12 | 1 | `REC_REQUIRES` | Mask of flags that must all be set before use |
| 13 | 1 | `REC_GRANTS` | Mask of flags set on success |
| 14 | 1 | `REC_SPECIAL` | `0` normal, `1` combination lock, `2` exit |
| 15 | 1 | `REC_DANGER` | `0` shows a hint on missing requirements, `1` triggers death |

## Puzzle flags

The constants in [game.inc](game.inc) define the bits in `gs_flags`. Startup and death clear that byte along with the rest of `game_state`. Death increments `death_count`, which sits outside the reset block and survives the restart.

An object succeeds when every flag in `REC_REQUIRES` is set. Success prints `REC_SUCCESS` and adds `REC_GRANTS` to `gs_flags` with `or`. A missing prerequisite prints `REC_FAIL`. If `REC_DANGER` is set, the game then restarts. A hint leaves progress intact.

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

After finding the lamp, either the wall markings or the loose stone can come first. After opening the cell door, the plaque and lever can also be used in either order. Both clues and the open grate are required at the vault panel. The wall markings show `A = 7` and the plaque shows `B = 9` with the rule, so the vault code is `(A shl 2) xor B = 28 xor 9 = 21`. The values are `CLUE_A_VALUE` and `CLUE_B_VALUE` in [game.inc](game.inc), and the object text is built from them with `%defstr`.

The *Escape the Cellar* CMSC 131 proposal (pages 3–5) describes the planned puzzle behavior and restart rules.
