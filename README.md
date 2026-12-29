# 4-bit MIPS Simulation

Design and simulation of a reduced **4-bit MIPS processor** with a **microprogrammed control unit**, **stack pointer (`$sp`) support**, and a **custom Python assembler** — built in **Logisim-evolution v4.0.0** for **CSE 210 (Computer Architecture Sessional)** at BUET (January 2026 semester, **Section B1 — Group 6**).

## Architecture Overview

- **Address bus:** 8 bits
- **Data bus:** 4 bits
- **Instruction width:** 16 bits
- **Control unit:** Microprogrammed via ROM (`control_rom.hex` / `control_rom.txt`, 16 control words) driving `Reg_Dst`, `ALU_Src`, `Mem_To_Reg`, `Reg_Write`, `Mem_Write`, `B_eq`, `B_neq`, `Jumpp`, and 3-bit `ALU_Op`
- **Memory:** Separate Instruction Memory (ROM, PC-addressed) and Data Memory (RAM, also used as stack memory via `$sp`)
- **Registers (4-bit each):**

| Register | Encoding | Purpose |
| :--- | :---: | :--- |
| `$zero` | `0` | Constant zero |
| `$t0`–`$t4` | `1`–`5` | Temporary registers |
| `$sp` | `6` | Stack pointer (bonus push/pop support via `sw`/`lw`) |

### Logisim Subcircuits (`B1_Group_6/finalCirc.circ`)

| Subcircuit | Role |
| :--- | :--- |
| `main` | Top-level single-cycle datapath tying together all active modules |
| `Instruction_Fetch` | Program counter (8-bit) and Instruction ROM (16-bit output) |
| `Instruction_Decode` | 7-register file, field splitters, `RegDst` routing, and writeback control |
| `Control_Unit` | Microprogrammed control ROM producing all control signals |
| `bigALU` | 4-bit ALU supporting add, subtract, AND, OR, NOR, shifts, and `Zero` flag |
| `data_memory` | Data/stack RAM with `MemWrite` control |
| `NextPc` | `PC + 1`, branch target (`beq`/`bneq` with `Zero`), and jump address logic |

*(The `.circ` file also retains unused stub subcircuits `IF_ID`, `ID_EX`, `Ex_Mem`, `Execution`, and `Write_Back`.)*

## Instruction Set (B1 — Group 6: `FOPNAKDHBLCIEMGJ`)

| Opcode | Hex | ID | Mnemonic | Type | Machine Encoding (16 bits) |
| :---: | :---: | :---: | :--- | :---: | :--- |
| `0` | `0x0` | `F` | `andi` | I | `opcode(4) \| dst(4) \| src1(4) \| imm(4)` |
| `1` | `0x1` | `O` | `bneq` | I | `opcode(4) \| src2(4) \| src1(4) \| imm(4)` |
| `2` | `0x2` | `P` | `j` | J | `opcode(4) \| target(8) \| 0(4)` |
| `3` | `0x3` | `N` | `beq` | I | `opcode(4) \| src2(4) \| src1(4) \| imm(4)` |
| `4` | `0x4` | `A` | `add` | R | `opcode(4) \| src1(4) \| src2(4) \| dst(4)` |
| `5` | `0x5` | `K` | `nor` | R | `opcode(4) \| src1(4) \| src2(4) \| dst(4)` |
| `6` | `0x6` | `D` | `subi` | I | `opcode(4) \| dst(4) \| src1(4) \| imm(4)` |
| `7` | `0x7` | `H` | `ori` | I | `opcode(4) \| dst(4) \| src1(4) \| imm(4)` |
| `8` | `0x8` | `B` | `addi` | I | `opcode(4) \| dst(4) \| src1(4) \| imm(4)` |
| `9` | `0x9` | `L` | `lw` | I | `opcode(4) \| dst(4) \| base(4) \| offset(4)` |
| `10` | `0xA` | `C` | `sub` | R | `opcode(4) \| src1(4) \| src2(4) \| dst(4)` |
| `11` | `0xB` | `I` | `sll` | S | `opcode(4) \| dst(4) \| src1(4) \| shamt(4)` |
| `12` | `0xC` | `E` | `and` | R | `opcode(4) \| src1(4) \| src2(4) \| dst(4)` |
| `13` | `0xD` | `M` | `sw` | I | `opcode(4) \| src2(4) \| base(4) \| offset(4)` |
| `14` | `0xE` | `G` | `or` | R | `opcode(4) \| src1(4) \| src2(4) \| dst(4)` |
| `15` | `0xF` | `J` | `srl` | S | `opcode(4) \| dst(4) \| src1(4) \| shamt(4)` |

> Note: In `assembler.py`, S-type instructions (`sll`, `srl`) are packed identically to I-type (`opcode | dst | src1 | shamt`) so `RegDst` routing in `Instruction_Decode` selects the destination register correctly.

## Repository Structure

```text
4-bit_MIPS_Simulation/
├── B1_Group_6/
│   ├── Jan_2026_CSE_210_MIPS.pdf   # Assignment specification
│   ├── finalCirc.circ              # Complete 4-bit MIPS circuit (Logisim-evolution v4.0.0)
│   ├── assembler.py                # Python assembler -> Logisim v2.0 raw hex
│   ├── control_rom.hex             # Microprogrammed control ROM image (Logisim format)
│   ├── control_rom.txt             # Control words (one per line)
│   ├── full_test.asm / .hex        # End-to-end test covering all 16 instructions
│   ├── integration_test.asm / .hex # Arithmetic, memory, branch, and jump test
│   ├── stack_test.asm / .hex       # LIFO stack push/pop test using $sp
│   ├── my_program.hex              # Sample assembled program
│   └── test_*.txt                  # Targeted tests (branch, jump, memory, program)
└── README.md
```

## How to Assemble & Run

### 1. Assemble a program (Python 3, standard library only)

```bash
cd B1_Group_6
python assembler.py full_test.asm full_test.hex
```

If `output.hex` is omitted, `assembler.py` writes to `program.hex` in Logisim `v2.0 raw` format.

### 2. Load and simulate in Logisim-evolution v4.0.0

1. Open `B1_Group_6/finalCirc.circ` in **Logisim-evolution v4.0.0**.
2. Load `B1_Group_6/control_rom.hex` into the ROM inside `Control_Unit` (if not already populated).
3. Load your assembled `.hex` file (e.g., `full_test.hex`, `integration_test.hex`, or `stack_test.hex`) into the ROM inside `Instruction_Fetch`.
4. Return to `main` and enable or step the clock (**Simulate → Tick Once** / **Auto-Tick Enabled**) to execute instructions and observe register/memory updates.

### Included Test Programs

- **`full_test.asm`**: Exercises immediate setup, arithmetic (`add`, `sub`, `subi`), logic (`and`, `or`, `nor`, `andi`, `ori`), shifts (`sll`, `srl`), memory (`sw`/`lw`), branches (`beq`/`bneq` with error traps), and halt (`j 18`).
- **`integration_test.asm`**: Tests `addi`, `add`, `sw`/`lw`, `sub`, `beq` (skipping a trap instruction), and `j 8`.
- **`stack_test.asm`**: Initializes `$sp = 15`, pushes `$t0` (`7`) and `$t1` (`4`), clears both registers, pops back in LIFO order into `$t2` (`4`) and `$t3` (`7`), and halts (`j 13`).

## Course Info

- **Course:** CSE 210 — Computer Architecture Sessional (January 2026)
- **Institution:** Bangladesh University of Engineering and Technology (BUET)
- **Group:** Section B1, Group 6
