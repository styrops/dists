.PHONY: build install start uninstall test versions update clean

VERSION := $(shell cat VERSION)

# What comes with cellsh besides its own programs. Each is a folder here that
# makes one WebAssembly file. In `package` it may suggest rules, and have scripts
# that are programs too, such as python3.
PROGRAMS ?= agent kubectl python

PREFIX ?= $(HOME)/.local
CONFIG = $(or $(XDG_CONFIG_HOME),$(HOME)/.config)
DATA = $(or $(XDG_DATA_HOME),$(HOME)/.local/share)
# Signs the bank with the programs. It is made the first time.
KEY ?= $(CONFIG)/cellsh/key

STAGE = build/stage
ROOT = build/root-$(VERSION).bank

# One file with cellsh and all programs: build/cellsh
build: | cellsh/Makefile
	$(MAKE) -C cellsh build
	for name in $(PROGRAMS); do $(MAKE) -C $$name build || exit 1; done
	rm -rf $(STAGE) $(ROOT)
	mkdir -p $(STAGE)/programs
	cp cellsh/bin/cellsh $(STAGE)
	cp cellsh/bin/programs/*.wasm $(STAGE)/programs
	for name in $(PROGRAMS); do \
	    cp $$name/target/wasm32-wasip1/release/$$name.wasm $(STAGE)/programs || exit 1; \
	    for file in $$name/package/*.rules $$name/package/*.sh; do \
	        case $$file in */build.sh) continue;; esac; \
	        if [ -e $$file ]; then cp $$file $(STAGE)/programs; fi; \
	    done; \
	done
	cellsh/root/build.sh $(STAGE)/cellsh "$(KEY)" "$(VERSION)" $(ROOT) > build/log || { cat build/log; exit 1; }
	CELLSH_ROOT="$(CURDIR)/$(ROOT)" cargo build --release --manifest-path cellsh/cli/Cargo.toml --target-dir build/target
	rm -f build/cellsh
	cp build/target/release/cellsh build/cellsh
	@echo "Made build/cellsh"

cellsh/Makefile:
	git submodule update --init

# A cellsh that runs is not written over: the new file takes the place of its
# name, or of a link with that name.
install: build
	mkdir -p "$(PREFIX)/bin"
	cp build/cellsh "$(PREFIX)/bin/.cellsh-new"
	mv -f "$(PREFIX)/bin/.cellsh-new" "$(PREFIX)/bin/cellsh"
	"$(PREFIX)/bin/cellsh" --compile "$(DATA)/cellsh/compiled"
	@echo
	@echo "Installed $(PREFIX)/bin/cellsh"
	@echo "Make a cell with:           cellsh new work"
	@echo "Give one the new programs:  cellsh upgrade NAME"
	@echo "Let services and schedules start with the computer:  make start"

# From the next start of the computer on. What runs now is left alone.
ifeq ($(shell uname),Darwin)
AGENTS = $(HOME)/Library/LaunchAgents
start:
	mkdir -p "$(AGENTS)"
	"$(PREFIX)/bin/cellsh" cron service > "$(AGENTS)/com.github.styrops.cellsh.cron.plist"
	"$(PREFIX)/bin/cellsh" network service > "$(AGENTS)/com.github.styrops.cellsh.network.plist"
	@echo
	@echo "They start the next time that you log in."
else
start:
	mkdir -p "$(CONFIG)/systemd/user"
	"$(PREFIX)/bin/cellsh" cron service > "$(CONFIG)/systemd/user/cellsh.service"
	"$(PREFIX)/bin/cellsh" network service > "$(CONFIG)/systemd/user/cellsh-network.service"
	systemctl --user daemon-reload
	systemctl --user enable cellsh cellsh-network
	@echo
	@echo "So that it also starts when you are not logged in:  loginctl enable-linger"
endif

# The cells stay.
uninstall:
	rm -f "$(PREFIX)/bin/cellsh"

# All programs by themselves, and then together.
test: build
	$(MAKE) -C cellsh test
	for name in $(PROGRAMS); do $(MAKE) -C $$name test || exit 1; done
	PROGRAMS="$(PROGRAMS)" tests/together.sh build/cellsh

versions:
	@git submodule status

# The newest of each. Commit it when `make test` went well.
update:
	git submodule update --init --remote
	@git submodule status

clean:
	rm -rf build
