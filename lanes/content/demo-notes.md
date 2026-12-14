# Demo notes: data table and content (Escabarte)

For the SUBMISSION demo. My part is about 2 minutes. Each member presents what they built, and mine is `data.asm`, `screens.asm` and the walkthrough.

## 1. The object table (`data.asm`)

**Show:** the table at the bottom of `data.asm`.

**Say:**
- Every interactive object is one **16-byte record**: three pointers and four bytes.

  | Offset | Size | Field | Meaning |
  | ---: | --- | --- | --- |
  | +0 | dd | `OBJ_NAME` | name shown in the menu |
  | +4 | dd | `OBJ_OK` | success text, starts `[OK]` |
  | +8 | dd | `OBJ_HINT` | hint text, starts `[HINT]` |
  | +12 | db | `OBJ_REQ` | flags needed before it works |
  | +13 | db | `OBJ_GRANT` | flags it gives when it works |
  | +14 | db | `OBJ_TYPE` | 0 normal, 1 combination lock, 2 exit |
  | +15 | db | `OBJ_DANGER` | 1 = using it too early kills |

- The `OBJ` macro writes one record per line (`dd` three pointers, `db` four bytes), so the 8 rows read like a table.
- The puzzle chain lives entirely in the REQ and GRANT bytes. For example, the vault panel needs `GRATE_OPEN_FLAG | CLUE_A_FLAG | CLUE_B_FLAG` = 0x32 and grants `TOKEN_FLAG`. There's no `if` per object in the code.
- Because every record is 16 bytes, the engine finds record *n* with one shift: `lookup_object` in `escape.asm` does `dec eax`, `shl eax, REC_SHIFT` (shift by 4 = multiply by 16), then `add eax, object_table`.
- **Size guard:** `%if (object_table_end - object_table) != OBJ_COUNT * REC_SIZE` → `%error`. If someone adds, drops or mis-sizes a row, the program doesn't assemble.

## 2. The clue texts

**Show:** `ok_markings` and `ok_plaque` in `data.asm`.

**Say:**
- The clue numbers aren't typed into the text. `%defstr CLUE_A_TEXT CLUE_A_VALUE` turns the value 5 from `game.inc` into the string `"5"`, so the text and `check_code` can never disagree.
- The markings draw the shift: a 5 with 2 left arrows (`%defstr SHIFT_TEXT COMBO_SHIFT`). The plaque gives the XOR in plain words. 5 shl 2 = 20 (10100), 20 xor 3 = 23 (10111), and the panel only has 1 and 0 buttons with 5 slots, so the player keys 10111.

## 3. The screens (`screens.asm`)

**Say:**
- `show_intro()` is called once by the engine, `show_death(reason)` by `die` in `state.asm`, and `show_victory(deaths)` by the engine at the win.
- All three are cdecl: the argument is read from `[ebp+8]`, the caller pops it, and each routine uses its own `enter`/`leave` frame. They touch only EAX and save it, so EBX, ESI, EDI and EBP are preserved.
- `show_death` picks the text from a pointer table indexed by `reason - 1`, and checks the bounds first with one unsigned compare (`jae`), which also rejects reason 0.
- Every screen starts with a marker line (`[DEAD]`, `[WIN] deaths=N`), and Moscoso's tests compare exactly those lines.

## 4. Tests (only if there's time)

```
make test-content
```

- `test-content-table` walks the table with `object_table + (index shl 4)` and prints every row, then diffs the output against `table.expected`. It checks the `[OK]` / `[HINT]` prefixes with `repe cmpsb`.
- `test-content-screens` sets known values in EBX/ESI/EDI before each screen call and fails if a routine changes them.

## Likely questions

- **Why 16 bytes, when the data only needs 15?** 3 dwords + 4 bytes is 16 exactly, so the DANGER byte also pads the record to a power of two. That's what lets the engine use `shl 4` instead of `imul`.
- **Why `align 4` before the table?** The pointers are dwords, so aligning keeps every `dd` on a 4-byte boundary.
- **What if the clue values change?** Change `CLUE_A_VALUE` / `CLUE_B_VALUE` / `COMBO_SHIFT` in `game.inc`. The texts (via `%defstr`) and `check_code` both follow, and the walkthrough math is the only thing to update by hand.
- **How do the deaths work?** The stone and the gate have DANGER = 1, so using them without their REQ flags shows their hint text as the character's doubt and asks "Do it anyway" or "Back off". Doing it anyway calls `die`. The wrong vault code is the third death, and feeling around the dark corridor (choice 2 in the door's `[DARK]` menu) is the fourth. All four end in `show_death`, then the restart clears the state block.
