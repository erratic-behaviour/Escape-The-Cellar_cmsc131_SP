# Run from the repository root: make test-death
DEATH_DIR := lanes/death
DEATH_BIN := $(DEATH_DIR)/test_death$(EXE)

$(DEATH_BIN): $(DEATH_DIR)/test_death.obj $(DEATH_DIR)/stubs.obj state.obj asm_io.obj driver.o
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

$(DEATH_DIR)/test_death.obj $(DEATH_DIR)/stubs.obj: asm_io.inc

test-death: $(DEATH_BIN) $(DEATH_DIR)/markers.expected
	@./$(DEATH_BIN) > $(DEATH_DIR)/run.out; status=$$?; \
	if [ $$status -ne 0 ]; then \
	    echo "FAIL: test-death (check $$status)"; \
	    rm -f $(DEATH_DIR)/run.out; exit $$status; \
	fi; \
	tr -d '\r' < $(DEATH_DIR)/run.out | grep '^\[' > $(DEATH_DIR)/markers.out; \
	if diff -u --strip-trailing-cr $(DEATH_DIR)/markers.expected $(DEATH_DIR)/markers.out; then \
	    echo "PASS: death state, counts, cdecl and markers"; status=0; \
	else \
	    echo "FAIL: death markers"; status=1; \
	fi; \
	rm -f $(DEATH_DIR)/run.out $(DEATH_DIR)/markers.out; \
	exit $$status

.PHONY: test-death
