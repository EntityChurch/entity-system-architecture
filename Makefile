# One entry point before every commit: what changed, the class of each file, the gates that class
# needs, and the new rules and fields to put question 8 to. No build here; this runs the spec gates.
# This repository is a specification: there is nothing to build, format or clean, and no test suite
# beyond the specification checks. The standard verbs exist for that reason: `lint` and `test` are
# those checks; `build`, `fmt` and `clean` say so and exit 0.
PYTHON ?= python3
TOOLS  ?= ../entity-system-arch-tools/spec-tool/cli.py

.PHONY: help preflight check lint test build fmt clean replay
help:                      ## list the targets
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | sed 's/:.*## /\t/'

preflight:                 ## the working tree against HEAD
	@$(PYTHON) $(TOOLS) preflight

check: preflight          ## the same as preflight

lint: preflight           ## the same as check: the specification checks

test: preflight           ## the same as check: a specification's tests are its checks

build:                     ## nothing to build: a specification
	@echo "build: a specification has nothing to build."

fmt:                       ## nothing to format: a specification
	@echo "fmt: a specification has nothing to format."

clean:                     ## nothing to clean: a specification
	@echo "clean: a specification has nothing to clean."

replay:                    ## make replay C=<sha>: one commit against its parent
	@$(PYTHON) $(TOOLS) preflight --commit $(C)
