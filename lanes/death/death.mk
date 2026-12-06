DEATH_DIR := lanes/death
DEATH_TEST := $(DEATH_DIR)/test_state$(EXE)

$(DEATH_TEST): $(DEATH_DIR)/test_state.obj state.obj screens.obj asm_io.obj driver.o
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

$(DEATH_DIR)/test_state.obj: asm_io.inc game.inc

DEATH_STUB_TEST := $(DEATH_DIR)/test_death$(EXE)

$(DEATH_STUB_TEST): $(DEATH_DIR)/test_death.obj $(DEATH_DIR)/stubs.obj state.obj asm_io.obj driver.o
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

$(DEATH_DIR)/test_death.obj $(DEATH_DIR)/stubs.obj: asm_io.inc

.PHONY: check-death-real check-death-stub
test-death: check-death-real check-death-stub
check-death-real: $(DEATH_TEST) $(DEATH_DIR)/markers.expected
check-death-stub: $(DEATH_STUB_TEST) $(DEATH_DIR)/markers.expected
check-death-real check-death-stub:
	@out='$<.out'; trap 'rm -f "$$out"' 0; \
	    ./$< > "$$out" || { status=$$?; cat "$$out"; exit $$status; }; \
	    tr -d '\r' < "$$out" | awk '/^\[/ { print $$1 }' | \
	    diff -u --strip-trailing-cr $(DEATH_DIR)/markers.expected -
	@echo PASS: two deaths reset all state and preserve the count

.PHONY: test-death
