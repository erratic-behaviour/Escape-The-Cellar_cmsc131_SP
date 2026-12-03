# Content lane test (Escabarte): builds lanes/content/test_content
# against screens.asm and checks its marker lines.
#
# The main Makefile owns NASM, ASFLAGS, CC, CFLAGS, LDFLAGS and EXE,
# so read it first. From the repo root:
#
#   make -f Makefile -f lanes/content/content.mk test-content
#
# Once the main Makefile has "-include lanes/*/*.mk", plain
# "make test-content" works too.
#
# Prints PASS or FAIL. FAIL shows a diff of the [MARKER] lines.

CONTENT_DIR := lanes/content
CONTENT_BIN := $(CONTENT_DIR)/test_content$(EXE)

$(CONTENT_BIN): $(CONTENT_DIR)/test_content.obj screens.obj asm_io.obj driver.o
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

screens.obj $(CONTENT_DIR)/test_content.obj: asm_io.inc

# Capture first so a crash fails the test instead of hiding in a pipe.
test-content: $(CONTENT_BIN)
	@./$(CONTENT_BIN) > $(CONTENT_DIR)/run.out || { \
	    echo "FAIL: test-content (driver exited with status $$?)"; exit 1; }; \
	tr -d '\r' < $(CONTENT_DIR)/run.out | grep '^\[' > $(CONTENT_DIR)/markers.out; \
	if diff -u --label markers.expected --label "what the driver printed" \
	        $(CONTENT_DIR)/markers.expected $(CONTENT_DIR)/markers.out; then \
	    echo "PASS: test-content"; status=0; \
	else \
	    echo "FAIL: test-content"; status=1; \
	fi; \
	rm -f $(CONTENT_DIR)/run.out $(CONTENT_DIR)/markers.out; \
	exit $$status

.PHONY: test-content
