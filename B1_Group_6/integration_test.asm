# 1. IMMEDIATE SETUP
addi $t0, $zero, 5    # $t0 = 5
addi $t1, $zero, 3    # $t1 = 3

# 2. ARITHMETIC LOGIC
add $t2, $t0, $t1     # $t2 = 5 + 3 = 8

# 3. DATA MEMORY WRITE & READ
sw $t2, 0($zero)      # Store 8 into memory address 0
lw $t3, 0($zero)      # Load the 8 from memory into $t3

# 4. SUBTRACTION & CONTROL FLOW PREP
sub $t4, $t3, $t0     # $t4 = 8 - 5 = 3

# 5. BRANCHING (Since $t4 and $t1 are both 3, this will branch)
# Offset is 1 (skips the next instruction: PC + 1 + 1)
beq $t4, $t1, 1       

# 6. SKIP TARGET (This should never execute)
addi $t0, $zero, 0    # If this executes, your branch failed

# 7. UNCONDITIONAL JUMP (Halts the program in an infinite loop)
j 8                   # Jumps back to itself at absolute address 8