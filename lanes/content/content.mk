# Content lane tests (Escabarte). Two drivers, both under lanes/content:
#
#   test_table    walks object_table in data.asm and prints every row,
#                 compared line for line with table.expected
#   test_content  calls the screens.asm routines, and its [MARKER]
#                 lines are compared with markers.expected
#
# The main Makefile owns NASM, ASFLAGS, CC, CFLAGS, LDFLAGS and EXE,
# so read it first. From the repo root:
#
#   make -f Makefile -f lanes/content/content.mk test-content
#
# Once the main Makefile has "-include lanes/*/*.mk", plain
# "make test-content" works too.
#
# Prints PASS or FAIL for each part. FAIL shows a diff.

CONTENT_DIR := lanes/content
CONTENT_BIN := $(CONTENT_DIR)/test_content$(EXE)
TABLE_BIN   := $(CONTENT_DIR)/test_table$(EXE)

$(CONTENT_BIN): $(CONTENT_DIR)/test_content.obj screens.obj asm_io.obj driver.o
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

$(TABLE_BIN): $(CONTENT_DIR)/test_table.obj data.obj asm_io.obj driver.o
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

screens.obj $(CONTENT_DIR)/test_content.obj $(CONTENT_DIR)/test_table.obj: asm_io.inc

test-content: test-content-table test-content-screens

# Capture first so a crash fails the test instead of hiding in a pipe.
test-content-table: $(TABLE_BIN)
	@./$(TABLE_BIN) > $(CONTENT_DIR)/table.out || { \
	    echo "FAIL: test-content-table (driver exited with status $$?)"; exit 1; }; \
	if diff -u --strip-trailing-cr --label table.expected --label "what the driver printed" \
	        $(CONTENT_DIR)/table.expected $(CONTENT_DIR)/table.out; then \
	    echo "PASS: test-content-table"; status=0; \
	else \
	    echo "FAIL: test-content-table"; status=1; \
	fi; \
	rm -f $(CONTENT_DIR)/table.out; \
	exit $$status

test-content-screens: $(CONTENT_BIN)
	@./$(CONTENT_BIN) > $(CONTENT_DIR)/run.out || { \
	    echo "FAIL: test-content-screens (driver exited with status $$?)"; exit 1; }; \
	tr -d '\r' < $(CONTENT_DIR)/run.out | grep '^\[' > $(CONTENT_DIR)/markers.out; \
	if diff -u --strip-trailing-cr --label markers.expected --label "what the driver printed" \
	        $(CONTENT_DIR)/markers.expected $(CONTENT_DIR)/markers.out; then \
	    echo "PASS: test-content-screens"; status=0; \
	else \
	    echo "FAIL: test-content-screens"; status=1; \
	fi; \
	rm -f $(CONTENT_DIR)/run.out $(CONTENT_DIR)/markers.out; \
	exit $$status

.PHONY: test-content test-content-table test-content-screens
