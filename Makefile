.DEFAULT_GOAL := help

define PRINT_HELP_PYSCRIPT
import re, sys

for line in sys.stdin:
	match = re.match(r'^([a-zA-Z_-]+):.*?## (.*)$$', line)
	if match:
		target, help = match.groups()
		print("%-40s %s" % (target, help))
endef
export PRINT_HELP_PYSCRIPT

help: install-hooks
	@python -c "$$PRINT_HELP_PYSCRIPT" < Makefile

.PHONY: install-hooks
install-hooks:  ## Install repo hooks
	@echo "Checking and installing hooks"
	@test -d .git/hooks || (echo "Looks like you are not in a Git repo" ; exit 1)
	@test -f hooks/pre-commit && \
		printf '#!/bin/sh\nexec bash hooks/pre-commit\n' > .git/hooks/pre-commit && \
		chmod +x .git/hooks/pre-commit || true
	@test -f hooks/commit-msg && \
		printf '#!/bin/sh\nexec bash hooks/commit-msg "$$@"\n' > .git/hooks/commit-msg && \
		chmod +x .git/hooks/commit-msg || true

# make test is a stub until the module has tests: terraform init -backend=false and terraform validate, with no
# AWS. CI (infrahouse/workflows' module CI) runs make bootstrap, make lint and make test.
.PHONY: test
test:  ## Validate the module, no AWS: terraform init -backend=false, then terraform validate
	terraform init -backend=false -input=false
	terraform validate

.PHONY: lint
lint:  ## Check code style
	yamllint .github/workflows
	terraform fmt -check -recursive

.PHONY: bootstrap
bootstrap: install-hooks ## bootstrap the development environment
	pip install -U "pip ~= 25.2"
	pip install -U "setuptools ~= 80.9"
	pip install -r requirements.txt

.PHONY: clean
clean: ## clean the repo from cruft
	find . -name '.terraform' -exec rm -fr {} +

.PHONY: fmt
fmt: format

.PHONY: format
format:  ## Use terraform fmt to format all files in the repo
	terraform fmt -recursive
