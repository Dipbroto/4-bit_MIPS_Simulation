import sys
import re

# B1 Group 6 Opcode mapping (FOPNAKDHBLCIEMGJ)
OPCODES = {
    'andi': 0, 'bneq': 1, 'j': 2, 'beq': 3, 
    'add': 4, 'nor': 5, 'subi': 6, 'ori': 7, 
    'addi': 8, 'lw': 9, 'sub': 10, 'sll': 11, 
    'and': 12, 'sw': 13, 'or': 14, 'srl': 15
}

REGISTERS = {
    '$zero': 0,
    '$t0': 1,
    '$t1': 2,
    '$t2': 3,
    '$t3': 4,
    '$t4': 5,
    '$sp': 6
}

def parse_reg(r_str):
    r = r_str.strip().replace(',', '')
    if r not in REGISTERS:
        raise ValueError(f"Unknown register {r}")
    return REGISTERS[r]

def parse_imm(imm_str):
    imm = int(imm_str.strip().replace(',', ''))
    # Ensure it's 4-bit two's complement or positive
    if imm < 0:
        imm = (1 << 4) + imm
    return imm & 0xF

def assemble_line(line):
    line = line.split('#')[0].strip()
    if not line: return None
    
    parts = re.split(r'[\s,]+', line)
    instr = parts[0].lower()
    
    if instr not in OPCODES:
        raise ValueError(f"Unknown instruction {instr}")
        
    opcode = OPCODES[instr]
    
    if instr in ['add', 'sub', 'and', 'or', 'nor']:
        # R-type: Opcode | Src1 | Src2 | Dst
        dst = parse_reg(parts[1])
        src1 = parse_reg(parts[2])
        src2 = parse_reg(parts[3])
        machine_code = (opcode << 12) | (src1 << 8) | (src2 << 4) | dst
        
    elif instr in ['sll', 'srl']:
        # FIXED: Pack S-Type identically to I-Type so RegDst (bits 11-8) routes correctly
        dst = parse_reg(parts[1])
        src1 = parse_reg(parts[2])
        shamt = parse_imm(parts[3])
        machine_code = (opcode << 12) | (dst << 8) | (src1 << 4) | shamt
        
    elif instr in ['addi', 'subi', 'andi', 'ori']:
        # I-type: Opcode | Dst | Src1 | Immdt
        dst = parse_reg(parts[1])
        src1 = parse_reg(parts[2])
        imm = parse_imm(parts[3])
        # FIXED: dst is shifted by 8, src1 is shifted by 4
        machine_code = (opcode << 12) | (dst << 8) | (src1 << 4) | imm
        
    elif instr in ['lw', 'sw']:
        # I-type: Opcode | Dst/Src2 | Base(Src1) | Offset
        dst = parse_reg(parts[1])
        match = re.match(r'(-?\d+)\((.+)\)', parts[2])
        if match:
            imm = parse_imm(match.group(1))
            src1 = parse_reg(match.group(2))
        else:
            raise ValueError(f"Invalid memory syntax in {line}")
        # FIXED: dst is shifted by 8, base(src1) is shifted by 4
        machine_code = (opcode << 12) | (dst << 8) | (src1 << 4) | imm
        
    elif instr in ['beq', 'bneq']:
        # I-type: Opcode | Src2 | Src1 | Immdt
        src1 = parse_reg(parts[1])
        src2 = parse_reg(parts[2])
        imm = parse_imm(parts[3])
        # FIXED: src2 is shifted by 8, src1 is shifted by 4
        machine_code = (opcode << 12) | (src2 << 8) | (src1 << 4) | imm
        
    elif instr == 'j':
        # J-type: Opcode | Target (8 bits) | 0 (4 bits)
        target = int(parts[1], 0)
        machine_code = (opcode << 12) | ((target & 0xFF) << 4) | 0
        
    else:
        raise ValueError(f"Format logic missing for {instr}")
        
    return machine_code

def main():
    if len(sys.argv) < 2:
        print("Usage: python assembler.py <input.asm> [output.hex]")
        return
        
    input_file = sys.argv[1]
    output_file = sys.argv[2] if len(sys.argv) > 2 else "program.hex"
    
    hex_codes = []
    with open(input_file, 'r') as f:
        for line in f:
            try:
                code = assemble_line(line)
                if code is not None:
                    hex_codes.append(f"{code:04x}")
            except Exception as e:
                print(f"Error parsing line '{line.strip()}': {e}")
                
    with open(output_file, 'w') as f:
        f.write("v2.0 raw\n")
        # Ensure single spaces separate the hex codes on one line or format them properly
        f.write(" ".join(hex_codes) + "\n")
        
    print(f"Successfully assembled {len(hex_codes)} instructions into {output_file}")

if __name__ == '__main__':
    main()