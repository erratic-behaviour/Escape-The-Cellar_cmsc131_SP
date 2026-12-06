DEATH_DIR := lanes/death
DEATH_TEST := $(DEATH_DIR)/test_state$(EXE)

$(DEATH_TEST): $(DEATH_DIR)/test_state.obj state.obj screens.obj asm_io.obj driver.o
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

$(DEATH_DIR)/test_state.obj: asm_io.inc game.inc

test-death: $(DEATH_TEST) $(DEATH_DIR)/markers.expected
	@out='$<.out'; trap 'rm -f "$$out"' 0; \
	    ./$< > "$$out" || { status=$$?; cat "$$out"; exit $$status; }; \
	    tr -d '\r' < "$$out" | awk '/^\[/ { print $$1 }' | \
	    diff -u --strip-trailing-cr $(DEATH_DIR)/markers.expected -
	@echo PASS: two deaths reset all state and preserve the count

.PHONY: test-death
