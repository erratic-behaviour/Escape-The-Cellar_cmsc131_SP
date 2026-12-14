# From the repo root: make test-puzzle
PUZZLE_DIR := lanes/puzzle
PUZZLE_FLAGS := $(PUZZLE_DIR)/test_flags$(EXE)
PUZZLE_OBJECTS := $(PUZZLE_DIR)/test_objects$(EXE)
PUZZLE_LOCK := $(PUZZLE_DIR)/test_lock$(EXE)

$(PUZZLE_FLAGS) $(PUZZLE_OBJECTS) $(PUZZLE_LOCK): $(PUZZLE_DIR)/test_%$(EXE): $(PUZZLE_DIR)/test_%.obj $(PUZZLE_DIR)/stubs.obj puzzle.obj asm_io.obj driver.o
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

$(PUZZLE_DIR)/test_flags.obj $(PUZZLE_DIR)/test_objects.obj $(PUZZLE_DIR)/test_lock.obj: $(PUZZLE_DIR)/checks.inc asm_io.inc game.inc
$(PUZZLE_DIR)/stubs.obj: game.inc

test-puzzle: test-puzzle1 test-puzzle2 test-puzzle3

test-puzzle1: $(PUZZLE_FLAGS)
	@./$<
	@echo PASS: Puzzle 1 flags

test-puzzle2: $(PUZZLE_OBJECTS) $(PUZZLE_DIR)/objects.input $(PUZZLE_DIR)/objects.expected
	@out='$<.out'; trap 'rm -f "$$out"' 0; \
	    ./$< < $(PUZZLE_DIR)/objects.input > "$$out" && diff -u --strip-trailing-cr $(PUZZLE_DIR)/objects.expected "$$out"
	@echo PASS: Puzzle 2 object outcomes

test-puzzle3: $(PUZZLE_LOCK) $(PUZZLE_DIR)/lock.input $(PUZZLE_DIR)/lock.expected
	@out='$<.out'; trap 'rm -f "$$out"' 0; \
	    ./$< < $(PUZZLE_DIR)/lock.input > "$$out" && diff -u --strip-trailing-cr $(PUZZLE_DIR)/lock.expected "$$out"
	@echo PASS: Puzzle 3 vault lock

.PHONY: test-puzzle test-puzzle1 test-puzzle2 test-puzzle3
