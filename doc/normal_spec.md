# Normal Specification

## 1. Overview

Normal is a minimal register-based peripheral designed for demonstrating UVM testbench methodology with SystemVerilog Assertions (SVA). It features an APB-Lite bus interface, a register file sub-module, and interrupt generation logic.

### 1.1 Features

- APB-Lite slave interface
- 4 x 32-bit registers organized as an array
- Error status register with 2 error flag bits
- Level-sensitive interrupt output
- Synchronous operation with active-low reset

### 1.2 Block Diagram

```
                    ┌─────────────────────────────────────────┐
                    │                normal                    │
                    │                                         │
    APB Bus         │  ┌───────────────────────────────────┐  │
   ─────────────────┼─►│         reg_file                  │  │
    paddr[7:0]      │  │                                   │  │
    pwdata[31:0]    │  │   regs[0] ── NORMAL_CTRL          │  │
    prdata[31:0]    │  │   regs[1] ── NORMAL_ERR ──────────┼──┼──► normal_interrupt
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
| `normal_interrupt` | Output | 1 | Level-sensitive interrupt output |

## 3. Register Map

### 3.1 Address Map

| Address | Name | Access | Reset Value | Description |
|---------|------|--------|-------------|-------------|
| 0x00 | NORMAL_CTRL | RW | 0x00000000 | Control register |
| 0x04 | NORMAL_ERR | RW | 0x00000000 | Error status register |
| 0x08 | RESERVED_0 | RW | 0x00000000 | Reserved for future use |
| 0x0C | RESERVED_1 | RW | 0x00000000 | Reserved for future use |

### 3.2 NORMAL_CTRL (0x00)

Control register for IP configuration.

| Bits | Field | Access | Reset | Description |
|------|-------|--------|-------|-------------|
| [0] | ENABLE | RW | 0 | IP enable bit |
| [2:1] | MODE | RW | 0 | Operating mode selection |
| [31:3] | RESERVED | RO | 0 | Reserved (reads as 0) |

### 3.3 NORMAL_ERR (0x04)

Error status register. Setting any bit in [1:0] triggers the interrupt output.

| Bits | Field | Access | Reset | Description |
|------|-------|--------|-------|-------------|
| [0] | IVLDMOD | RW | 0 | Invalid mode error flag |
| [1] | INVDVAL | RW | 0 | Invalid value error flag |
| [31:2] | RESERVED | RO | 0 | Reserved (reads as 0) |

**Interrupt Behavior:**
- `normal_interrupt = |NORMAL_ERR[1:0]`
- Interrupt is asserted (HIGH) when either `IVLDMOD` or `INVDVAL` is set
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
assign normal_interrupt = |u_reg_file.regs[1][1:0];  // NORMAL_ERR bits [1:0]
```

| NORMAL_ERR[1:0] | normal_interrupt |
|-----------------|------------------|
| 2'b00 | 0 |
| 2'b01 | 1 |
| 2'b10 | 1 |
| 2'b11 | 1 |

## 5. Architecture

### 5.1 Module Hierarchy

```
normal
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
- `normal_interrupt` output is deasserted (LOW)
- APB interface returns to idle state

## 8. Verification Properties

The following properties must hold for correct operation:

### 8.1 Assertion Properties

| Property | Description |
|----------|-------------|
| ERR_IMPLIES_IRQ | When `NORMAL_ERR[1:0] != 0`, `normal_interrupt` must be HIGH |
| NO_ERR_NO_IRQ | When `NORMAL_ERR[1:0] == 0`, `normal_interrupt` must be LOW |
| IVLDMOD_IRQ | On rising edge of `IVLDMOD`, `normal_interrupt` must be HIGH |
| INVDVAL_IRQ | On rising edge of `INVDVAL`, `normal_interrupt` must be HIGH |

### 8.2 Coverage Points

| Cover Point | Description |
|-------------|-------------|
| C1_IVLDMOD | `IVLDMOD` bit rising edge |
| C2_INVDVAL | `INVDVAL` bit rising edge |
| C3_BOTH_ERRORS | Both error bits set simultaneously |
| C4_IRQ_ASSERT | `normal_interrupt` rising edge |
| C5_IRQ_DEASSERT | `normal_interrupt` falling edge |

## 9. Timing Diagrams

### 9.1 Interrupt Assertion

```
        ┌───┐   ┌───┐   ┌───┐   ┌───┐   ┌───┐
  clk   │   │   │   │   │   │   │   │   │   │
      ──┘   └───┘   └───┘   └───┘   └───┘   └──

                        ┌───────────────────────
  NORMAL_ERR.IVLDMOD ───┘

                        ┌───────────────────────
  normal_interrupt ─────┘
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
  NORMAL_ERR[1:0]       └───────────────────────

  ──────────────────────┐
  normal_interrupt      └───────────────────────
                        │
                    Combinational
                    (same cycle)
```

## 10. Application Notes

### 10.1 Typical Usage

1. Configure the IP by writing to `NORMAL_CTRL`
2. Monitor `normal_interrupt` signal for error conditions
3. When interrupt is asserted, read `NORMAL_ERR` to determine error source
4. Clear error bits by writing 0 to `NORMAL_ERR`

### 10.2 Software Example

```c
// Check for errors
if (read_reg(NORMAL_INTERRUPT)) {
    uint32_t error = read_reg(NORMAL_ERR);
    
    if (error & 0x1) {
        // Handle IVLDMOD error
    }
    if (error & 0x2) {
        // Handle INVDVAL error
    }
    
    // Clear errors
    write_reg(NORMAL_ERR, 0x0);
}
```

## 11. Revision History

| Version | Date | Description |
|---------|------|-------------|
| 1.0 | 2026-01-22 | Initial release |
| 1.1 | 2026-01-23 | Renamed from simple_error_ip to normal |
| 1.2 | 2026-01-23 | Updated register names (NORMAL_CTRL, NORMAL_ERR) and field names (IVLDMOD, INVDVAL) |
