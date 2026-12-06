# From the repo root: make -f Makefile -f lanes/engine/engine.mk test-engine
ENGINE_DIR  := lanes/engine
ENGINE_TEST := $(ENGINE_DIR)/test_strings$(EXE)

$(ENGINE_TEST): $(ENGINE_DIR)/test_strings.obj engine.obj asm_io.obj driver.o
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

$(ENGINE_DIR)/test_strings.obj: asm_io.inc

# A failed check exits with its number, which stops make here.
test-engine: $(ENGINE_TEST)
	@./$<
	@echo PASS: Engine 3 str_len and copy_text

.PHONY: test-engine
