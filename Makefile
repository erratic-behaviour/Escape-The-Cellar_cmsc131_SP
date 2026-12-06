# CMSC 131 build.
#
# Usage:
#   make              build the program (default: escape)
#   make run          build, then run it
#   make replay       build, then run it the way check does, with no diff
#   make check        build, run against PROG.input if it exists, and diff
#                     the output against PROG.expected
#   make test-lanes   run all lane tests
#   make clean        delete build output
#
# Point it at a different program with PROG:
#   make PROG=lab1 run
#
# On Windows the binary is called mingw32-make. Block 1 has you alias it to
# make, so every command above works under either name.

# Windows sets OS=Windows_NT in the environment and a native make imports it.
# That alone isn't enough. A make built for MSYS2 or Cygwin reports OS as
# empty even on Windows, and such a make is easy to end up with by accident,
# so asking uname as well is what stops this file from quietly picking the
# Linux branch on a Windows machine and failing several steps later.
UNAME := $(shell uname -s 2>/dev/null)

ifeq ($(OS),Windows_NT)
  PLATFORM := windows
else ifneq (,$(findstring MINGW,$(UNAME)))
  PLATFORM := windows
else ifneq (,$(findstring MSYS,$(UNAME)))
  PLATFORM := windows
else ifneq (,$(findstring CYGWIN,$(UNAME)))
  PLATFORM := windows
else
  PLATFORM := $(UNAME)
endif

NASM := nasm
CC   := gcc

ifeq ($(PLATFORM),windows)
  # COFF objects, and the linker needs telling this is a console program
  # rather than a windowed one.
  ASFLAGS := -f win32
  LDFLAGS := -Wl,-subsystem,console
  EXE     := .exe
else
  # ELF objects. -d ELF_TYPE reaches asm_io.inc and asm_io.asm, where it
  # strips the leading underscore that C uses on Windows but not here.
  #
  # -no-pie matters: gcc has defaulted to position-independent executables
  # since Ubuntu 17.10, and the absolute addressing in this course's assembly
  # cannot be relocated that way. Without it the link fails with
  # "relocation R_386_32 ... can not be used when making a PIE object".
  ASFLAGS := -f elf32 -d ELF_TYPE
  LDFLAGS := -no-pie
  EXE     :=
endif

CFLAGS := -m32

PROG ?= escape
BIN  := $(PROG)$(EXE)

$(BIN): $(PROG).obj asm_io.obj driver.o $(if $(filter escape,$(PROG)),puzzle.obj engine.obj data.obj screens.obj state.obj)
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

build: $(BIN)

%.obj: %.asm
	$(NASM) $(ASFLAGS) $< -o $@

escape.obj puzzle.obj data.obj screens.obj state.obj: asm_io.inc game.inc
engine.obj: asm_io.inc

driver.o: driver.c cdecl.h
	$(CC) $(CFLAGS) -c $< -o $@

run: $(BIN)
	./$(BIN)

# check feeds $(PROG).input on stdin when that file exists. Every program that
# calls read_int needs it so check can run unattended.
#
# $(wildcard) is make's own test rather than the shell's, which keeps this one
# line working the same way under Git Bash and under a Linux shell.
STDIN := $(if $(wildcard $(PROG).input),< $(PROG).input,)

# The captured output lives here for the length of one check, then goes away.
OUTPUT := $(PROG).check.out

# replay is the same run check performs, with the comparison left off, so the
# bytes check reads can be read by a person. They should match a run you typed
# at yourself: read_int and read_char print what they read when stdin is not a
# terminal, which puts back the echo a keyboard would have supplied. replay is
# how you look at that rather than take it on faith.
replay: $(BIN)
	@./$(BIN) $(STDIN)

# --strip-trailing-cr matters on Windows: the .exe emits Windows line endings
# (\r\n) while $(PROG).expected is stored with Unix ones (\n). Without it
# every line differs invisibly and check fails on output that is actually
# correct. It is harmless everywhere else.
#
# The two --label flags name the sides of the diff. Without them the second
# side prints as -, which is what diff calls stdin, and a student reading a
# failure has to work out which half came from where.
#
# The output is captured to a file first, and the program's status is read
# before the comparison runs. An older recipe piped the program straight into
# diff, and a pipeline reports the status of its last command alone. A program
# that printed the right bytes and then died therefore passed the check. The
# capture closes that hole: a nonzero status fails the check on its own, and
# the message says so.
check: $(if $(filter escape,$(PROG)),escape.input) $(PROG).expected $(BIN)
	@./$(BIN) $(STDIN) > $(OUTPUT); \
	status=$$?; \
	if [ $$status -ne 0 ]; then \
	    echo "FAIL: $(PROG) exited with status $$status."; \
	    echo "      The output was:"; \
	    sed -n '1,20p' $(OUTPUT) | sed 's/^/      /'; \
	    rm -f $(OUTPUT); \
	    exit 1; \
	fi; \
	if diff -u --strip-trailing-cr --label "$(PROG).expected" --label "what $(PROG) printed" $(PROG).expected $(OUTPUT); then \
	    echo "OK: $(PROG) matches $(PROG).expected"; \
	    rm -f $(OUTPUT); \
	else \
	    rm -f $(OUTPUT); \
	    exit 2; \
	fi

clean:
	rm -f *.obj *.o *.exe $(PROG) $(PROG).check.out lanes/*/*.obj lanes/*/*.exe lanes/*/*.out \
	    $(patsubst %.asm,%,$(wildcard lanes/*/test_*.asm))

include lanes/content/content.mk lanes/death/death.mk lanes/engine/engine.mk lanes/puzzle/puzzle.mk

test-lanes: test-content test-death test-engine test-puzzle

.PHONY: build run replay check clean test-lanes
