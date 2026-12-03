# One entry point before every commit: what changed, the class of each file, the gates that class
# needs, and the new rules and fields to put question 8 to. No build here; this runs the spec gates.
PYTHON ?= python3
TOOLS  ?= ../entity-system-arch-tools/spec-tool/cli.py

.PHONY: help preflight check replay
help:                      ## list the targets
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | sed 's/:.*## /\t/'

preflight:                 ## the working tree against HEAD
	@$(PYTHON) $(TOOLS) preflight

check: preflight          ## the same as preflight

replay:                    ## make replay C=<sha>: one commit against its parent
	@$(PYTHON) $(TOOLS) preflight --commit $(C)
