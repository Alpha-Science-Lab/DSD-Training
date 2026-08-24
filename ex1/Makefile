# ============================================================
# CMOS AND Gate
# Simulation + FPGA Synthesis
# Target: Tang Nano 9K
# ============================================================


# ------------------------------------------------------------
# Tools
# ------------------------------------------------------------

VERILATOR = verilator
GTKWAVE   = gtkwave
GW_SH     = LD_LIBRARY_PATH=/tools/gowin_eda/IDE/lib QT_QPA_PLATFORM=offscreen DISPLAY= gw_sh
LOADER    = openFPGALoader

# ------------------------------------------------------------
# Design
# ------------------------------------------------------------

SIM_TOP   = tb

RTL_DIR   = rtl
SIM_DIR   = tb
SYNTH_DIR = synth

BUILD_DIR = build
SIM_BUILD = $(BUILD_DIR)/sim

RTL_SRCS  = \
	$(RTL_DIR)/cmos_and_g.v

SIM_SRCS  = \
	$(RTL_SRCS) \
	$(SIM_DIR)/$(SIM_TOP).v

BITSTREAM = $(SYNTH_DIR)/impl/pnr/tang9k_bit.fs

# ------------------------------------------------------------
# Simulation
# ------------------------------------------------------------

.PHONY: sim

sim:
	@mkdir -p $(SIM_BUILD)
	$(VERILATOR) \
		--binary \
		--timing \
		--trace \
		-Wall \
		-Wno-fatal \
		--top-module $(SIM_TOP) \
		$(SIM_SRCS) \
		-Mdir $(SIM_BUILD)
	$(SIM_BUILD)/V$(SIM_TOP)

# ------------------------------------------------------------
# Waveform Viewer
# ------------------------------------------------------------

.PHONY: wave

wave:
	$(GTKWAVE) cmos_and_g.vcd

# ------------------------------------------------------------
# FPGA Synthesis
# ------------------------------------------------------------

.PHONY: synth

synth:
	cd $(SYNTH_DIR) && $(GW_SH) synth.tcl

# ------------------------------------------------------------
# Program FPGA
# ------------------------------------------------------------

.PHONY: program

program:
	$(LOADER) -b tangnano9k $(BITSTREAM)

# ------------------------------------------------------------
# Clean
# ------------------------------------------------------------

.PHONY: clean

clean:
	rm -rf $(BUILD_DIR)
	rm -f *.vcd
	rm -rf $(SYNTH_DIR)/impl
	

# ------------------------------------------------------------
# Help
# ------------------------------------------------------------

.PHONY: help

help:
	@echo ""
	@echo "Available targets:"
	@echo ""
	@echo "  make sim      - Run Verilator simulation"
	@echo "  make wave     - Open waveform in GTKWave"
	@echo "  make synth    - Synthesize for Tang Nano 9K"
	@echo "  make program  - Program Tang Nano 9K"
	@echo "  make clean    - Remove generated files"
	@echo ""
