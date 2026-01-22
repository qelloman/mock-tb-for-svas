# Simple Error IP Specification

## 1. Overview

The Simple Error IP is a minimal register-based peripheral designed for demonstrating UVM testbench methodology with SystemVerilog Assertions (SVA). It features an APB-Lite bus interface, a register file sub-module, and interrupt generation logic.

### 1.1 Features

- APB-Lite slave interface
- 4 x 32-bit registers organized as an array
- Error status register with 2 error flag bits
- Level-sensitive interrupt output
- Synchronous operation with active-low reset

### 1.2 Block Diagram

```
                    ┌─────────────────────────────────────────┐
                    │           simple_error_ip               │
                    │                                         │
    APB Bus         │  ┌───────────────────────────────────┐  │
   ─────────────────┼─►│         reg_file                  │  │
    paddr[7:0]      │  │                                   │  │
    pwdata[31:0]    │  │   regs[0] ── CTRL_REG             │  │
    prdata[31:0]    │  │   regs[1] ── ERROR_STATUS ────────┼──┼──► interrupt
    pwrite          │  │   regs[2] ── RESERVED_0           │  │
    psel            │  │   regs[3] ── RESERVED_1           │  │
    penable         │  │                                   │  │
    pready          │  └───────────────────────────────────┘  │
                    │                                         │
                    └─────────────────────────────────────────┘
```

## 2. Signal Description

### 2.1 Clock and Reset

| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `clk` | Input | 1 | System clock (positive edge triggered) |
| `rst_n` | Input | 1 | Asynchronous active-low reset |

### 2.2 APB Interface

| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `paddr` | Input | 8 | APB address bus |
| `pwdata` | Input | 32 | APB write data bus |
| `prdata` | Output | 32 | APB read data bus |
| `pwrite` | Input | 1 | APB write enable (1=write, 0=read) |
| `psel` | Input | 1 | APB peripheral select |
| `penable` | Input | 1 | APB enable (access phase) |
| `pready` | Output | 1 | APB ready (always 1, no wait states) |

### 2.3 Interrupt

| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `interrupt` | Output | 1 | Level-sensitive interrupt output |

## 3. Register Map

### 3.1 Address Map

| Address | Name | Access | Reset Value | Description |
|---------|------|--------|-------------|-------------|
| 0x00 | CTRL_REG | RW | 0x00000000 | Control register |
| 0x04 | ERROR_STATUS | RW | 0x00000000 | Error status register |
| 0x08 | RESERVED_0 | RW | 0x00000000 | Reserved for future use |
| 0x0C | RESERVED_1 | RW | 0x00000000 | Reserved for future use |

### 3.2 CTRL_REG (0x00)

Control register for IP configuration.

| Bits | Field | Access | Reset | Description |
|------|-------|--------|-------|-------------|
| [0] | enable | RW | 0 | IP enable bit |
| [2:1] | mode | RW | 0 | Operating mode selection |
| [31:3] | reserved | RO | 0 | Reserved (reads as 0) |

### 3.3 ERROR_STATUS (0x04)

Error status register. Setting any bit in [1:0] triggers the interrupt output.

| Bits | Field | Access | Reset | Description |
|------|-------|--------|-------|-------------|
| [0] | error_0 | RW | 0 | Error flag 0 |
| [1] | error_1 | RW | 0 | Error flag 1 |
| [31:2] | reserved | RO | 0 | Reserved (reads as 0) |

**Interrupt Behavior:**
- `interrupt = |ERROR_STATUS[1:0]`
- Interrupt is asserted (HIGH) when either `error_0` or `error_1` is set
- Interrupt is deasserted (LOW) when both error bits are cleared

## 4. Functional Description

### 4.1 APB Protocol

The IP implements APB-Lite protocol with no wait states:

```
        ┌───┐   ┌───┐   ┌───┐   ┌───┐   ┌───┐
  clk   │   │   │   │   │   │   │   │   │   │
      ──┘   └───┘   └───┘   └───┘   └───┘   └──

            ┌───────────────┐
  psel    ──┘               └──────────────────
                    ┌───────┐
  penable ──────────┘       └──────────────────
            ┌───────────────┐
  paddr   ──┤    ADDR       ├──────────────────
            └───────────────┘
            ┌───────────────┐
  pwdata  ──┤    DATA       ├────────────────── (write)
            └───────────────┘
                            ┌───────┐
  prdata  ──────────────────┤ DATA  ├────────── (read)
                            └───────┘
  pready  ─────────────────────────────────────  (always HIGH)
                │           │
             SETUP       ACCESS
             PHASE       PHASE
```

- **Setup Phase**: `psel=1`, `penable=0` - Address and control signals are valid
- **Access Phase**: `psel=1`, `penable=1` - Data transfer occurs
- `pready` is always HIGH (no wait states)

### 4.2 Register Access

- **Write**: Occurs on rising edge of `clk` when `psel & penable & pwrite` is HIGH
- **Read**: Combinational; `prdata` reflects register value when `psel & penable & ~pwrite`

### 4.3 Interrupt Generation

The interrupt output is a combinational function of the error status register:

```systemverilog
assign interrupt = |u_reg_file.regs[1][1:0];  // ERROR_STATUS bits [1:0]
```

| ERROR_STATUS[1:0] | interrupt |
|-------------------|-----------|
| 2'b00 | 0 |
| 2'b01 | 1 |
| 2'b10 | 1 |
| 2'b11 | 1 |

## 5. Architecture

### 5.1 Module Hierarchy

```
simple_error_ip
└── u_reg_file (reg_file)
    └── regs[0:3] (register array)
```

### 5.2 Register File Sub-module

The register file is implemented as a separate sub-module with registers stored in a single array:

```systemverilog
logic [DATA_WIDTH-1:0] regs [0:NUM_REGS-1];
```

This design pattern:
- Simplifies register management
- Enables easy RAL backdoor access via HDL paths
- Allows SVA to bind directly to the register array
- Mirrors common industrial verification patterns

## 6. Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `NUM_REGS` | 4 | Number of registers in the register file |
| `DATA_WIDTH` | 32 | Data bus width |
| `ADDR_WIDTH` | 8 | Address bus width |

## 7. Reset Behavior

On assertion of `rst_n` (LOW):
- All registers are cleared to 0
- `interrupt` output is deasserted (LOW)
- APB interface returns to idle state

## 8. Verification Properties

The following properties must hold for correct operation:

### 8.1 Assertion Properties

| Property | Description |
|----------|-------------|
| A1 | When `ERROR_STATUS[1:0] != 0`, `interrupt` must be HIGH |
| A2 | When `ERROR_STATUS[1:0] == 0`, `interrupt` must be LOW |
| A3 | On rising edge of `error_0`, `interrupt` must be HIGH |
| A4 | On rising edge of `error_1`, `interrupt` must be HIGH |

### 8.2 Coverage Points

| Cover Point | Description |
|-------------|-------------|
| C1 | `error_0` bit rising edge |
| C2 | `error_1` bit rising edge |
| C3 | Both error bits set simultaneously |
| C4 | Interrupt assertion |
| C5 | Interrupt deassertion |

## 9. Timing Diagrams

### 9.1 Interrupt Assertion

```
        ┌───┐   ┌───┐   ┌───┐   ┌───┐   ┌───┐
  clk   │   │   │   │   │   │   │   │   │   │
      ──┘   └───┘   └───┘   └───┘   └───┘   └──

                        ┌───────────────────────
  ERROR_STATUS[0] ──────┘

                        ┌───────────────────────
  interrupt       ──────┘
                        │
                    Combinational
                    (same cycle)
```

### 9.2 Interrupt Deassertion

```
        ┌───┐   ┌───┐   ┌───┐   ┌───┐   ┌───┐
  clk   │   │   │   │   │   │   │   │   │   │
      ──┘   └───┘   └───┘   └───┘   └───┘   └──

  ──────────────────────┐
  ERROR_STATUS[1:0]     └───────────────────────

  ──────────────────────┐
  interrupt             └───────────────────────
                        │
                    Combinational
                    (same cycle)
```

## 10. Application Notes

### 10.1 Typical Usage

1. Configure the IP by writing to `CTRL_REG`
2. Monitor `interrupt` signal for error conditions
3. When interrupt is asserted, read `ERROR_STATUS` to determine error source
4. Clear error bits by writing 0 to `ERROR_STATUS`

### 10.2 Software Example

```c
// Check for errors
if (read_reg(INTERRUPT_STATUS)) {
    uint32_t error = read_reg(ERROR_STATUS);
    
    if (error & 0x1) {
        // Handle error 0
    }
    if (error & 0x2) {
        // Handle error 1
    }
    
    // Clear errors
    write_reg(ERROR_STATUS, 0x0);
}
```

## 11. Revision History

| Version | Date | Description |
|---------|------|-------------|
| 1.0 | 2026-01-22 | Initial release |
