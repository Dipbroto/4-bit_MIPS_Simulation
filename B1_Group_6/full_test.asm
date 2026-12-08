# ==========================================
# 1. IMMEDIATE SETUP & SUBTRACTION
# ==========================================
addi $t0, $zero, 5    # (00) $t0 = 5
addi $t1, $zero, 3    # (01) $t1 = 3
subi $t4, $t0, 1      # (02) $t4 = 5 - 1 = 4

# ==========================================
# 2. STANDARD ARITHMETIC
# ==========================================
add $t2, $t0, $t1     # (03) $t2 = 5 + 3 = 8
sub $t3, $t2, $t1     # (04) $t3 = 8 - 3 = 5

# ==========================================
# 3. LOGICAL OPERATIONS
# ==========================================
and $t0, $t3, $t1     # (05) $t0 = 5(0101) & 3(0011) = 1
or  $t1, $t3, $t1     # (06) $t1 = 5(0101) | 3(0011) = 7
nor $t2, $t0, $zero   # (07) $t2 = ~(1 | 0) = 1110 (14)

# ==========================================
# 4. SHIFT OPERATIONS
# ==========================================
sll $t0, $t1, 1       # (08) $t0 = 7(0111) << 1 = 1110 (14)
srl $t3, $t4, 1       # (09) $t3 = 4(0100) >> 1 = 0010 (2)

# ==========================================
# 5. MEMORY WRITE & READ
# ==========================================
sw  $t3, 0($zero)     # (10) Store 2 into Memory Address 0
lw  $t4, 0($zero)     # (11) Load the 2 from Memory into $t4

# ==========================================
# 6. IMMEDIATE LOGICAL
# ==========================================
andi $t0, $t1, 3      # (12) $t0 = 7(0111) & 3 = 3
ori  $t1, $t4, 8      # (13) $t1 = 2(0010) | 8 = 10

# ==========================================
# 7. CONTROL FLOW (BRANCH & JUMP)
# ==========================================
# Branch 1: beq. $t3(2) equals $t4(2), so this will BRANCH.
beq $t3, $t4, 1       # (14) Skip the next instruction (PC + 1 + 1)
addi $zero, $zero, 0  # (15) ERROR TRAP: If this executes, beq failed.

# Branch 2: bneq. $t0(3) != $t1(10), so this will BRANCH.
bneq $t0, $t1, 1      # (16) Skip the next instruction (PC + 1 + 1)
addi $zero, $zero, 0  # (17) ERROR TRAP: If this executes, bneq failed.

# Jump: j. Infinite halt loop.
j 18                  # (18) Jumps to absolute address 18 continuously.