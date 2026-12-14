BATS ?= bats
SCRIPTS := bin/* install.sh

.PHONY: test lint

test:
	$(BATS) tests

lint:
	shellcheck -x $(SCRIPTS)
