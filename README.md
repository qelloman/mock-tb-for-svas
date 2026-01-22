# Simple Error IP - UVM Testbench with SVA

A minimal UVM testbench demonstrating SystemVerilog Assertions (SVA) with register verification. This project showcases how to bind SVA directly to DUT internal signals for cycle-accurate assertion checking.

## Overview

This testbench was created to demonstrate:
- SVA binding directly to DUT register arrays (0 cycle lag)
- UVM RAL (Register Abstraction Layer) with HDL backdoor paths
- APB-Lite bus protocol verification
- Assertion coverage with IMC reporting

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              tb_top                                          │
│                                                                              │
│  ┌─────────────────┐              ┌──────────────────────────────────────┐  │
│  │  APB Interface  │              │           DUT: simple_error_ip       │  │
│  │    (apb_if)     │◄────────────►│                                      │  │
│  │                 │              │  ┌────────────────────────────────┐  │  │
│  └────────┬────────┘              │  │   reg_file (sub-module)        │  │  │
│           │                       │  │                                │  │  │
│           │ uvm_config_db         │  │   regs[0] ── CTRL_REG          │  │  │
│           ▼                       │  │   regs[1] ── ERROR_STATUS ─────┼──┼──► interrupt
│  ┌─────────────────────────────┐  │  │   regs[2] ── RESERVED_0        │  │  │
│  │      UVM Testbench          │  │  │   regs[3] ── RESERVED_1        │  │  │
│  │                             │  │  └────────────────────────────────┘  │  │
│  │  - RAL Model                │  │                                      │  │
│  │  - APB Agent                │  └──────────────────┬───────────────────┘  │
│  │  - Scoreboard               │                     │                      │
│  │  - Predictor                │                     │ bind                 │
│  └─────────────────────────────┘                     ▼                      │
│                                        ┌─────────────────────────────────┐  │
│                                        │   SVA Module (error_ip_sva)     │  │
│                                        │                                 │  │
│                                        │   Samples directly:             │  │
│                                        │   - u_reg_file.regs[0:3]        │  │
│                                        │   - interrupt                   │  │
│                                        │                                 │  │
│                                        │   4 Assertions + 5 Cover Points │  │
│                                        └─────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────┘
```

## Directory Structure

```
ral-tb5/
├── rtl/
│   ├── reg_file.sv              # Register sub-module with regs[0:3] array
│   └── simple_error_ip.sv       # Top-level DUT with APB interface
│
├── tb/
│   ├── pkg/
│   │   └── error_ip_tb_pkg.sv   # Main testbench package
│   ├── interface/
│   │   └── apb_if.sv            # APB bus interface
│   ├── ral/
│   │   └── error_ip_ral_pkg.sv  # RAL model with backdoor paths
│   ├── agent/
│   │   ├── apb_seq_item.sv      # APB transaction
│   │   ├── apb_driver.sv        # APB driver
│   │   ├── apb_monitor.sv       # APB monitor
│   │   ├── apb_sequencer.sv     # APB sequencer
│   │   ├── apb_agent.sv         # APB agent
│   │   └── apb_adapter.sv       # RAL to APB adapter
│   ├── env/
│   │   ├── error_ip_scoreboard.sv
│   │   └── error_ip_env.sv
│   ├── test/
│   │   ├── error_ip_base_test.sv
│   │   └── error_ip_test_seq.sv
│   ├── sva/
│   │   └── error_ip_sva.sv      # SVA module + bind statement
│   └── top/
│       └── tb_top.sv            # Top-level testbench
│
├── doc/
│   └── simple_error_ip_spec.md  # IP specification document
│
├── sim/
│   ├── Makefile                 # Build and run targets
│   ├── filelist.f               # Source file list
│   └── coverage.tcl             # IMC coverage script
│
├── .gitignore
├── README.md
└── PROMPT.md                    # Prompt used to generate this project
```

## Quick Start

### Prerequisites

- Cadence Xcelium 24.03 or later
- UVM 1.1d or later (included with Xcelium)
- GTKWave (optional, for viewing VCD waveforms)

### Run Simulation

```bash
cd sim

# Run simulation
make sim

# View waveforms
make waves

# Generate assertion coverage report
make cov

# Clean generated files
make clean
```

### Expected Output

```
UVM_INFO @ 315000: reporter [SVA_A3] PASS: error_status[0] rose, interrupt=1
UVM_INFO @ 315000: reporter [SVA_C1] COVERED: error_status[0] rose
UVM_INFO @ 315000: reporter [SVA_C4] COVERED: interrupt rose
...
UVM_INFO @ 1015000: uvm_test_top [TEST] ************ TEST PASSED ************
```

## Key Features

### 1. SVA Direct Binding (0 Cycle Lag)

The SVA module binds directly to DUT internal signals, ensuring perfect synchronization:

```systemverilog
// In error_ip_sva.sv
bind simple_error_ip error_ip_sva #(...) u_sva (
  .clk       (clk),
  .rst_n     (rst_n),
  .regs      (u_reg_file.regs),    // Direct access to register array
  .interrupt (interrupt)
);
```

### 2. Register Array Pattern

Registers are stored as an array (common in industrial designs):

```systemverilog
// In reg_file.sv
logic [DATA_WIDTH-1:0] regs [0:NUM_REGS-1];
// regs[0] = CTRL_REG
// regs[1] = ERROR_STATUS
```

### 3. RAL Backdoor Access

RAL model configured with HDL paths for backdoor read/write:

```systemverilog
// In error_ip_ral_pkg.sv
add_hdl_path("tb_top.u_dut.u_reg_file");
ctrl_reg.add_hdl_path_slice("regs[0]", 0, 32);
error_status.add_hdl_path_slice("regs[1]", 0, 32);
```

### 4. UVM Info Messages from SVA

Assertions report pass/fail with timestamps via UVM messaging:

```systemverilog
A1_ERROR_IMPLIES_IRQ: assert property (p_error_implies_interrupt)
  `uvm_info("SVA_A1", $sformatf("PASS: error_status=0x%0h, interrupt=%b", 
            error_status[1:0], interrupt), UVM_HIGH)
  else
  `uvm_error("SVA_A1", $sformatf("FAIL: error_status=0x%0h but interrupt=%b", 
             error_status[1:0], interrupt))
```

## Assertions

| Assertion | Description |
|-----------|-------------|
| A1_ERROR_IMPLIES_IRQ | When `error_status[1:0] != 0`, `interrupt` must be HIGH |
| A2_NO_ERROR_NO_IRQ | When `error_status[1:0] == 0`, `interrupt` must be LOW |
| A3_ERROR_BIT0_IRQ | On rising edge of `error_status[0]`, `interrupt` must be HIGH |
| A4_ERROR_BIT1_IRQ | On rising edge of `error_status[1]`, `interrupt` must be HIGH |

## Cover Points

| Cover Point | Description |
|-------------|-------------|
| C1_ERROR_BIT0 | `error_status[0]` rising edge |
| C2_ERROR_BIT1 | `error_status[1]` rising edge |
| C3_BOTH_ERRORS | Both error bits set (0x3) |
| C4_IRQ_ASSERT | `interrupt` rising edge |
| C5_IRQ_DEASSERT | `interrupt` falling edge |

## Register Map

| Address | Name | Description |
|---------|------|-------------|
| 0x00 | CTRL_REG | Control register |
| 0x04 | ERROR_STATUS | Error status (bits [1:0] trigger interrupt) |
| 0x08 | RESERVED_0 | Reserved |
| 0x0C | RESERVED_1 | Reserved |

## Makefile Targets

| Target | Description |
|--------|-------------|
| `make sim` | Run simulation (generates waves.vcd) |
| `make sim_gui` | Run simulation with Xcelium GUI |
| `make waves` | Open waves.vcd with GTKWave |
| `make cov` | Generate assertion coverage report |
| `make cov_gui` | Open coverage in IMC GUI |
| `make clean` | Clean generated files |

## Design Decisions

### Why Direct DUT Signal Binding?

Three approaches were considered for SVA-register synchronization:

| Approach | Sync | Complexity | Chosen |
|----------|------|------------|--------|
| Shadow Interface (UVM-driven) | 1-2 cycle lag | High | No |
| Package Variables | 1 cycle lag | Medium | No |
| **Direct DUT Signals** | **0 cycle lag** | **Low** | **Yes** |

Direct binding was chosen because:
1. Perfect synchronization with DUT behavior
2. No timing ambiguity in assertions
3. Simpler implementation
4. Standard SVA methodology

### Why Register Array?

The register file uses an array pattern (`regs[0:N-1]`) instead of individual registers because:
1. Mirrors common industrial design patterns
2. Simplifies RAL backdoor path configuration
3. Easier to scale for more registers
4. Common in deployment testbenches

## References

- [UVM 1.2 Reference Manual](https://www.accellera.org/downloads/standards/uvm)
- [SystemVerilog LRM (IEEE 1800-2017)](https://ieeexplore.ieee.org/document/8299595)
- See `PROMPT.md` for the conversation that generated this project

## License

This project is provided for educational purposes.
