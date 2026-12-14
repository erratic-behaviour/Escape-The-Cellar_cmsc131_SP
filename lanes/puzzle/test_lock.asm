%include "lanes/puzzle/checks.inc"

%macro expect_code 2
        call_one check_code, %1
        expect  eax, %2
%endmacro

%macro vault_hint 1
        mov     byte [flags], %1
        expect_object OBJ_VAULT_PANEL, OUT_HINT
        expect  byte [flags], %1
        expect  dword [die_reason], 0
%endmacro

segment .text
_asm_main:
        expect_code 23, 1               ; (5 shl 2) xor 3
        expect_code 6, 0                ; 5 xor 3 without the shift
        expect_code 22, 0
        expect_code 0, 0
        expect_code 5, 0
        expect_code 3, 0
        expect_code -1, 0

        vault_hint 0x12                 ; grate closed
        vault_hint 0x30                 ; clue A unread
        vault_hint 0x22                 ; clue B unread

        mov     byte [flags], 0x32
        expect_object OBJ_VAULT_PANEL, OUT_OK
        expect  byte [flags], 0x72
        expect  dword [die_reason], 0

        expect_object OBJ_VAULT_PANEL, OUT_HINT ; repeat: no code prompt, next input unread
        expect  byte [flags], 0x72
        expect  dword [die_reason], 0

        mov     byte [flags], 0x32
        expect_object OBJ_VAULT_PANEL, OUT_DEATH
        expect  byte [flags], 0x32
        expect  dword [die_reason], 3

        mov     dword [die_reason], 0
        expect_object OBJ_VAULT_PANEL, OUT_HINT ; B steps back without a code
        expect  byte [flags], 0x32
        expect  dword [die_reason], 0

        expect_object OBJ_VAULT_PANEL, OUT_HINT ; end of input at the prompt
        expect  byte [flags], 0x32
        expect  dword [die_reason], 0

        xor     eax, eax
.failed:
        ret
