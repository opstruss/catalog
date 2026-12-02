.PHONY: lint test

# The tests run the opstruss and the tools that mise.toml pins, ahead of any
# others in PATH. OPSTRUSS=<path> tests another opstruss, such as a build
# of a source checkout.
OPSTRUSS ?= $(shell mise which opstruss)
export PATH := $(abspath $(dir $(OPSTRUSS))):$(shell mise bin-paths | tr '\n' ':')$(PATH)

# The recipes run each tool by its path. make 3.81, the make of macOS,
# looks up a command that needs no shell in the PATH that it started with,
# where it can find the shim of mise, and the shim builds PATH again with
# the directories of mise behind the others, so an opstruss elsewhere in
# PATH would win over the one above.
SHELLCHECK := $(shell mise which shellcheck)
ACTIONLINT := $(shell mise which actionlint)
TESTSCRIPT := $(shell mise which testscript)

# The Docker CLI finds its compose plugin and its contexts there, also in a
# test that sets HOME to a directory of its own.
DOCKER_CONFIG ?= $(HOME)/.docker
export DOCKER_CONFIG

# The tests of compose that start containers need a Docker daemon, which
# the macOS runners of GitHub lack; inputs.txtar and config.txtar need only
# the docker CLI, and nocompose.txtar not even that. So do the tests of s3
# that run a storage.
TESTS := $(wildcard tests/*/*.txtar)
DOCKER := $(shell docker info >/dev/null 2>&1 && echo yes)
ifneq ($(DOCKER),yes)
SKIPPED := $(filter-out tests/compose/inputs.txtar tests/compose/config.txtar tests/compose/nocompose.txtar,$(filter tests/compose/%,$(TESTS))) tests/s3/backend.txtar tests/s3/migrate.txtar tests/s3/moto.txtar
endif

# The tests of s3 need plugin backends, from level 1.1 of opstruss: an
# older one, as the release that mise.toml pins until then, leaves them
# out. The level is what init writes in a new opstruss.yaml.
LEVEL := $(shell dir=$$(mktemp -d) && cd "$$dir" && "$(OPSTRUSS)" init --name level >/dev/null 2>&1; sed -n 's/^opstruss: "\(.*\)"$$/\1/p' "$$dir/opstruss.yaml"; rm -rf "$$dir")
ifeq ($(LEVEL),1.0)
SKIPPED += $(filter tests/s3/%,$(TESTS))
endif
TESTS := $(filter-out $(SKIPPED),$(TESTS))

# check-extra-masked-returns finds a command whose failure a $(...) in an
# argument hides, as cmd "$(sha256 file)". Python, of the callback of
# ansible, is only parsed: py_compile would write bytecode into the plugin.
lint:
	$(SHELLCHECK) -o check-extra-masked-returns $(wildcard lib/*.sh plugins/*/*.sh examples/*/*.sh)
	python3 -c 'import ast, sys; [ast.parse(open(f).read(), f) for f in sys.argv[1:]]' $(wildcard plugins/*/*.py)
	$(ACTIONLINT)

test:
	$(if $(SKIPPED),@echo 'skipped without a Docker daemon or level 1.1 of opstruss: $(sort $(SKIPPED))')
	$(TESTSCRIPT) -e CATALOG=$(CURDIR) -e DOCKER_CONFIG $(TESTS)
