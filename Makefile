# DSD-101 — one command per job.
#
# This Makefile exists so you never have to remember a long Verilator line
# again. Read it once: it IS the workflow from the README, written down.
#
#   make            show this help
#   make ex01       lint + build + run Exercise 01, prints PASS/FAIL
#   make ex01-wave  same, then open the waveform in GTKWave
#   make lab01      run teaching lab 01 (see lessons/labs/README.md)
#   make labs       run every lab back to back (a self-test of your toolchain)
#   make clean      delete all generated build/sim files
#
# Everything runs inside the `dsd` toolbox container, which is where the
# toolchain lives. Override if your setup differs, e.g.:
#   make ex01 RUN=              # run verilator straight from the host
#   make ex01 CONTAINER=mybox   # use a different container
#
# `make` itself only exists inside the container, so the normal way in is:
#   toolbox run -c dsd make ex01
# The check below notices we are already inside a container and stops adding
# another `toolbox run` prefix (you cannot nest them).

CONTAINER ?= dsd
ifneq ($(wildcard /run/.containerenv),)
  RUN ?=
else
  RUN ?= toolbox run -c $(CONTAINER)
endif

VERILATOR ?= $(RUN) verilator
GTKWAVE   ?= $(RUN) gtkwave
IVERILOG  ?= $(RUN) iverilog
VVP       ?= $(RUN) vvp

# --binary  build a standalone executable simulator
# --timing  honour #delays and @(posedge clk) inside testbenches
# --trace   allow $dumpvars to write a .vcd waveform
# -Wall     every lint warning on; warnings are errors, which is what you want
VFLAGS ?= --binary --timing --trace -Wall -j 4

# Icarus Verilog: slower, no lint, but a TRUE 4-state simulator. Verilator is
# 2-state, so X and Z silently become 0 there. Use Icarus whenever you need to
# see X/Z, or as a second opinion on what the language standard really says.
IFLAGS ?= -g2012 -Wall

# Uninitialised-value hunt: randomise anything Verilator would have called X,
# then run twice. If results differ between seeds, your design depends on an
# uninitialised value -- a real bug that 2-state simulation normally hides.
XFLAGS ?= --x-assign unique --x-initial unique

LABS := lessons/labs

.DEFAULT_GOAL := help
.PHONY: help ex01 ex01-lint ex01-run ex01-wave ex01-icarus ex01-xhunt labs clean

help:
	@echo "DSD-101 targets"
	@echo "  make ex01          lint + build + run Exercise 01 (basic gates)"
	@echo "  make ex01-wave     ... then open ex01.vcd in GTKWave"
	@echo "  make ex01-icarus   re-run Exercise 01 on Icarus (true 4-state X/Z)"
	@echo "  make ex01-xhunt    run twice with random X-fill; differing output = bug"
	@echo "  make lab01..07     run one teaching lab from lessons/labs/"
	@echo "  make lab01-icarus  run that lab on the 4-state simulator instead"
	@echo "  make labs          run all labs (toolchain self-test)"
	@echo "  make clean         remove obj_dir/ and *.vcd everywhere"
	@echo ""
	@echo "Lessons: lessons/README.md    Labs: lessons/labs/README.md"

# ---------------------------------------------------------------------------
# Exercise 01 — basic combinational logic
# ---------------------------------------------------------------------------
EX01_DIR  := 01_basic_logic
EX01_TOP  := tb_gates
EX01_SRCS := rtl/gates_top.sv tb/tb_gates.sv

# Step 1: lint only. Seconds instead of a minute, catches most beginner bugs.
ex01-lint:
	cd $(EX01_DIR) && $(VERILATOR) --lint-only -Wall --top-module $(EX01_TOP) $(EX01_SRCS)

# Step 2+3: compile to C++, link, then execute the resulting simulator.
ex01: ex01-lint
	cd $(EX01_DIR) && $(VERILATOR) $(VFLAGS) --top-module $(EX01_TOP) $(EX01_SRCS)
	cd $(EX01_DIR) && ./obj_dir/V$(EX01_TOP)

# Re-run the existing binary without rebuilding (only useful after `make ex01`).
ex01-run:
	cd $(EX01_DIR) && ./obj_dir/V$(EX01_TOP)

# Step 4: look at it. Text says WHAT failed, waveforms say WHEN and WHY.
ex01-wave: ex01
	cd $(EX01_DIR) && $(GTKWAVE) ex01.vcd

# Same design, 4-state simulator. Any X/Z that Verilator hid shows up here.
ex01-icarus:
	cd $(EX01_DIR) && $(IVERILOG) $(IFLAGS) -s $(EX01_TOP) -o $(EX01_TOP).vvp $(EX01_SRCS)
	cd $(EX01_DIR) && $(VVP) $(EX01_TOP).vvp

# Uninitialised-value hunt. Same binary, two different random X fills.
# Identical output = no dependence on uninitialised state. Different = bug.
ex01-xhunt:
	cd $(EX01_DIR) && $(VERILATOR) $(VFLAGS) $(XFLAGS) --top-module $(EX01_TOP) $(EX01_SRCS)
	@echo "--- seed 1 ---"
	cd $(EX01_DIR) && ./obj_dir/V$(EX01_TOP) +verilator+rand+reset+2 +verilator+seed+1
	@echo "--- seed 2 ---"
	cd $(EX01_DIR) && ./obj_dir/V$(EX01_TOP) +verilator+rand+reset+2 +verilator+seed+99999

# ---------------------------------------------------------------------------
# Teaching labs — each lab is ONE self-contained .sv file in lessons/labs/
# `make lab03` finds lessons/labs/lab03_*.sv and runs it.
# ---------------------------------------------------------------------------

# More specific pattern, so it wins over lab% for `make lab01-icarus`.
lab%-icarus:
	@f=$$(ls $(LABS)/lab$*_*.sv 2>/dev/null | head -1); \
	if [ -z "$$f" ]; then echo "No lab 'lab$*'."; ls $(LABS)/lab*.sv; exit 1; fi; \
	top=$$(basename $$f .sv); \
	echo "=== $$top (Icarus, 4-state) ==="; \
	cd $(LABS) && $(IVERILOG) $(IFLAGS) -s $$top -o $$top.vvp $$(basename $$f) && $(VVP) $$top.vvp

lab%:
	@f=$$(ls $(LABS)/$@_*.sv 2>/dev/null | head -1); \
	if [ -z "$$f" ]; then echo "No lab named '$@'. Available:"; ls $(LABS)/lab*.sv; exit 1; fi; \
	top=$$(basename $$f .sv); \
	echo "=== $$top ==="; \
	cd $(LABS) && $(VERILATOR) $(VFLAGS) --top-module $$top $$(basename $$f) && ./obj_dir/V$$top

labs:
	@for f in $(LABS)/lab*.sv; do \
		n=$$(basename $$f .sv | cut -d_ -f1); \
		$(MAKE) --no-print-directory $$n || exit 1; \
		echo ""; \
	done
	@echo "All labs completed."

# Open a lab's waveform: make wave-lab02
wave-lab%:
	@f=$$(ls $(LABS)/lab$**_*.sv 2>/dev/null | head -1); \
	top=$$(basename $$f .sv); \
	cd $(LABS) && $(GTKWAVE) $$top.vcd

# ---------------------------------------------------------------------------
clean:
	rm -rf $(EX01_DIR)/obj_dir $(LABS)/obj_dir
	rm -f  $(EX01_DIR)/*.vcd $(LABS)/*.vcd $(EX01_DIR)/*.vvp $(LABS)/*.vvp
	@echo "Clean. Regenerate anything with 'make ex01' or 'make labs'."
