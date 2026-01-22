#===============================================================================
# Makefile for Error IP UVM Testbench
#===============================================================================

XRUN = xrun
IMC  = imc

RTL_DIR = ../rtl
TB_DIR  = ../tb

RTL_FILES = \
    $(RTL_DIR)/reg_file.sv \
    $(RTL_DIR)/simple_error_ip.sv

TB_FILES = \
    $(TB_DIR)/interface/apb_if.sv \
    $(TB_DIR)/ral/error_ip_ral_pkg.sv \
    $(TB_DIR)/pkg/error_ip_tb_pkg.sv \
    $(TB_DIR)/sva/error_ip_sva.sv \
    $(TB_DIR)/top/tb_top.sv

UVM_OPTS = -uvm +UVM_VERBOSITY=UVM_MEDIUM

COV_OPTS = -coverage a -covoverwrite

XRUN_OPTS = -64bit \
            -sv \
            -access +rwc \
            -timescale 1ns/1ps \
            $(UVM_OPTS) \
            $(COV_OPTS) \
            -incdir $(TB_DIR)/pkg \
            -incdir $(TB_DIR)/interface \
            -incdir $(TB_DIR)/ral \
            -incdir $(TB_DIR)/agent \
            -incdir $(TB_DIR)/env \
            -incdir $(TB_DIR)/test \
            -incdir $(TB_DIR)/sva

TEST ?= error_ip_base_test

# VCD waveform file
VCD_FILE = waves.vcd

.PHONY: all sim sim_gui waves cov cov_gui clean help

all: sim

sim:
	$(XRUN) $(XRUN_OPTS) \
		$(RTL_FILES) \
		$(TB_FILES) \
		+UVM_TESTNAME=$(TEST) \
		-l sim.log
	@echo ""
	@echo "=============================================="
	@echo "Waveform file generated: $(VCD_FILE)"
	@echo "View with: make waves"
	@echo "=============================================="

sim_gui:
	$(XRUN) $(XRUN_OPTS) \
		$(RTL_FILES) \
		$(TB_FILES) \
		+UVM_TESTNAME=$(TEST) \
		-gui \
		-l sim.log

# Open waveform viewer (GTKWave)
waves:
	@if [ -f $(VCD_FILE) ]; then \
		echo "Opening $(VCD_FILE) with GTKWave..."; \
		gtkwave $(VCD_FILE) &; \
	else \
		echo "Error: $(VCD_FILE) not found. Run 'make sim' first."; \
	fi

cov:
	$(IMC) -load cov_work/scope/test -exec coverage.tcl -logfile imc.log

cov_gui:
	$(IMC) -load cov_work/scope/test &

clean:
	rm -rf xcelium.d cov_work *.log *.shm *.key *.vcd INCA_libs waves.shm *.trn *.dsn

help:
	@echo "Usage:"
	@echo "  make sim       - Run simulation (generates waves.vcd)"
	@echo "  make sim_gui   - Run simulation with Xcelium GUI"
	@echo "  make waves     - Open waves.vcd with GTKWave"
	@echo "  make cov       - Generate coverage report"
	@echo "  make cov_gui   - Open coverage in IMC GUI"
	@echo "  make clean     - Clean generated files"
	@echo ""
	@echo "Variables:"
	@echo "  TEST=<name>    - Specify test (default: error_ip_base_test)"
