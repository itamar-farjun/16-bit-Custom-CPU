# Custom 16-bit Multi-Cycle RISC CPU

## Overview
This repository contains the VHDL implementation of a custom 16-bit Von Neumann RISC processor. Developed as an independent personal project out of a passion for computer architecture, it covers the complete logic design of the CPU core from scratch, including a custom Instruction Set Architecture (ISA), Control Unit (FSM), ALU, and Register File.

The design is verified in simulation (Vivado) with a dedicated testbench, and has been deployed on a Digilent Arty S7 (Xilinx Spartan-7) FPGA board and debugged on hardware with the Vivado Integrated Logic Analyzer (ILA).

### Highlights
- **12-instruction ISA**, 16-bit instruction word with a 4-bit opcode
- **Multi-cycle datapath** built around a single shared 16-bit data bus
- **17-state FSM control unit** handling fetch, decode and execute
- **Custom ALU** with zero-flag generation, and a **16 × 16-bit register file**
- **Verification:** VHDL testbench running directed test programs, with waveform debugging
- **On-hardware debug:** deployed on the Arty S7 and debugged with the Vivado ILA

### Datapath & Block Diagram
```mermaid
graph TD

    Bus["16-bit Data Bus"]

    subgraph Control_Unit_Section [Control & Decode]
        CU["Control Unit (FSM)"]
        IR["Instruction Register"]
    end

    subgraph Memory_Interface [Memory Interface]
        MAR["Memory Address Register"]
        MDR["Memory Data Register"]
        RAM["External RAM"]
    end

    subgraph Execution_Path [Execution & Registers]
        PC["Program Counter"]
        RegFile["Register File"]
        ALU["ALU"]
    end

    PC -->|"PC_Out"| Bus
    Bus -->|"PC_In"| PC

    Bus -->|"IR_In"| IR
    IR -->|"Imm/Addr"| Bus

    RegFile -->|"Data_Out"| Bus
    Bus -->|"Data_In"| RegFile

    ALU -->|"ALU_Out"| Bus

    Bus -->|"MAR_In"| MAR
    Bus -->|"MDR_In"| MDR
    MDR -->|"MDR_Out"| Bus

    IR -->|"Opcode"| CU
    RegFile -->|"A_In / B_In"| ALU
    ALU -->|"Z_Flag"| CU

    MAR -->|"Mem_Addr"| RAM
    RAM -->|"Data_In"| MDR
    MDR -->|"Data_Out"| RAM
    CU -->|"Mem_Ctrl"| RAM
```

## Instruction Set Architecture (ISA)

| Opcode | Mnemonic | Operation |
|--------|----------|-----------|
| 0000 | ADD   | Rd ← Ra + Rb |
| 0001 | SUB   | Rd ← Ra − Rb |
| 0010 | DIV   | Rd ← Ra / Rb (0 on divide-by-zero) |
| 0011 | MOD   | Rd ← Ra mod Rb (0 on divide-by-zero) |
| 0100 | AND   | Rd ← Ra AND Rb |
| 0101 | OR    | Rd ← Ra OR Rb |
| 1000 | LOAD  | Load a register from memory |
| 1001 | STORE | Store a register to memory |
| 1010 | LDI   | Load an immediate value into a register |
| 1100 | JMP   | Unconditional jump |
| 1101 | JZ    | Jump if the zero flag is set |
| 1111 | HALT  | Stop execution |

## Control Unit
Every instruction starts with a shared three-step fetch (`Fetch_T0`–`Fetch_T2`) followed by `Decode`. Execution then takes one to three more states depending on the instruction class (ALU, LOAD, STORE, LDI, JMP, JZ, HALT), for 17 states in total.

## Architecture: Advantages and Disadvantages
The CPU is based on a Multi-Cycle Von Neumann architecture. This design choice presents specific trade-offs:

**Advantages:**
* **Resource Efficiency:** By using a Multi-Cycle approach, complex functional units like the ALU and single memory buses are shared across different clock cycles, significantly saving hardware resources (LUTs).
* **Unified Memory:** The Von Neumann architecture allows data and instructions to reside in the same memory space, simplifying memory management and reducing the need for dual memory interfaces.
* **Higher Clock Speed:** Breaking down instructions into smaller, distinct stages (Fetch, Decode, Execute) allows the processor to run at a higher clock frequency compared to a single-cycle implementation.

**Disadvantages:**
* **Throughput:** It takes several clock cycles (3 to 6) to complete a single instruction, resulting in a lower IPC (Instructions Per Cycle) compared to pipelined processors.
* **Memory Bottleneck:** Since both instructions and data share the same bus, they cannot be accessed simultaneously, creating a potential bottleneck during memory-intensive operations.

## Project Structure
| File | Description |
|------|-------------|
| `CPU_TopLevel.vhd` | Top-level datapath and shared bus |
| `Control_Unit.vhd` | FSM-based control unit |
| `ALU.vhd` | Arithmetic logic unit with zero flag |
| `Register_File.vhd` | 16 × 16-bit register file |
| `PC_reg.vhd`, `Reg_16bit.vhd` | Program counter and general 16-bit registers |
| `CPU_TB.vhd` | Simulation testbench with a test program in RAM |
| `cpu_fpga_top.vhd` | FPGA wrapper for the Arty S7 (program ROM, LED output) |

## Testing
- **Simulation:** the testbench loads a short program (LDI, MOD, STORE, HALT) into a behavioral RAM model, and the results are checked on the waveform.
- **Hardware:** an FPGA wrapper runs a branch test (LDI, ADD, JZ, HALT) from on-chip ROM and shows the program-counter address on the board LEDs, with internal signals captured by the ILA.

## Future Work
* Replace the combinational DIV/MOD with a multi-cycle divider to raise the maximum clock frequency.
* Add a self-checking testbench with `assert`-based checks.
* Implementation of a hardware debouncer for physical push-button inputs.
* Development of a Python-based Assembler to automate machine-code generation.

## Tools
VHDL · Xilinx Vivado 2024.1 · Spartan-7 (xc7s25) · Digilent Arty S7
