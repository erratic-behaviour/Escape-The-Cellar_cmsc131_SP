; ============================================================
; game.inc - Escape the Cellar: shared names and constants
; Group AssMB | CMSC 131
; ============================================================

; ------------------------------------------------------------
; Puzzle flag bits (stored in the single flags byte)
;   *_BIT  = bit number (use with shl / bt)
;   *_FLAG = mask       (use with test / or / and + complement)
; ------------------------------------------------------------
LAMP_BIT         equ 0     ; the lamp has been found, cellar is lit
CLUE_A_BIT       equ 1     ; wall markings have been read
KEY_BIT          equ 2     ; rusty key taken from the loose stone
DOOR_OPEN_BIT    equ 3     ; cell door is unlocked
CLUE_B_BIT       equ 4     ; plaque read: second clue and the rule
GRATE_OPEN_BIT   equ 5     ; lever pulled, vault grate open
TOKEN_BIT        equ 6     ; vault opened, exit token taken
SPARE_BIT        equ 7     ; reserved for an extra puzzle

LAMP_FLAG        equ (1 << LAMP_BIT)
CLUE_A_FLAG      equ (1 << CLUE_A_BIT)
KEY_FLAG         equ (1 << KEY_BIT)
DOOR_OPEN_FLAG   equ (1 << DOOR_OPEN_BIT)
CLUE_B_FLAG      equ (1 << CLUE_B_BIT)
GRATE_OPEN_FLAG  equ (1 << GRATE_OPEN_BIT)
TOKEN_FLAG       equ (1 << TOKEN_BIT)
SPARE_FLAG       equ (1 << SPARE_BIT)

; ------------------------------------------------------------
; Text storage in the restartable state block
; ------------------------------------------------------------
INPUT_BUF_SIZE   equ 32

; Blank lines after each input and before the closing ========== rule
GAP_LINES        equ 3

; ------------------------------------------------------------
; Interactive objects (index into the object table, 0-based)
; Menu choices are one-based.
; ------------------------------------------------------------
OBJ_BED            equ 0   ; finds the lamp
OBJ_WALL_MARKINGS  equ 1   ; clue A (needs LAMP)
OBJ_LOOSE_STONE    equ 2   ; rusty key (needs LAMP, DANGER)
OBJ_CELL_DOOR      equ 3   ; needs KEY, then the dark corridor (type 3)
OBJ_WALL_PLAQUE    equ 4   ; clue B (needs DOOR_OPEN)
OBJ_LEVER          equ 5   ; opens vault grate (needs DOOR_OPEN)
OBJ_VAULT_PANEL    equ 6   ; combination lock (special type 1)
OBJ_EXIT_GATE      equ 7   ; victory (special type 2, DANGER)
OBJ_COUNT          equ 8

; ------------------------------------------------------------
; 16-byte object record layout (base + index * 16)
; ------------------------------------------------------------
OBJ_NAME         equ 0     ; dd  pointer to name shown in menu
OBJ_OK           equ 4     ; dd  pointer to success text
OBJ_HINT         equ 8     ; dd  pointer to hint text
OBJ_REQ          equ 12    ; db  flags required before it works
OBJ_GRANT        equ 13    ; db  flags granted when it works
OBJ_TYPE         equ 14    ; db  0 normal, 1 combo lock, 2 exit, 3 door
OBJ_DANGER       equ 15    ; db  1 = fatal if used too early
REC_SIZE         equ 16
REC_SHIFT        equ 4     ; shl by 4 = * 16

TYPE_NORMAL      equ 0
TYPE_LOCK        equ 1
TYPE_EXIT        equ 2
TYPE_DOOR        equ 3     ; asks what to do in the dark corridor

OUT_OK           equ 0
OUT_HINT         equ 1
OUT_DEATH        equ 2
OUT_WIN          equ 3

DEATH_DARK       equ 1
DEATH_GATE       equ 2
DEATH_CODE       equ 3
DEATH_FEEL       equ 4     ; felt around the dark corridor

; Combination-lock clues used by both the story text and the code check.
; The vault code is (CLUE_A_VALUE shl COMBO_SHIFT) xor CLUE_B_VALUE,
; keyed in binary on a panel with CODE_SLOTS slots.
%define CLUE_A_VALUE 5
%define CLUE_B_VALUE 3
%define COMBO_SHIFT  2
%define CODE_SLOTS   5
%if ((CLUE_A_VALUE << COMBO_SHIFT) ^ CLUE_B_VALUE) >= (1 << CODE_SLOTS)
  %error "the vault code must fit in CODE_SLOTS binary digits"
%endif
