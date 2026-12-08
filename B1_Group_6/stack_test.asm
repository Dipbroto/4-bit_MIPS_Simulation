# 1. INITIALIZE STACK POINTER
addi $sp, $zero, 15   # Set $sp to the highest memory address (15)

# 2. LOAD TEST DATA
addi $t0, $zero, 7    # Data 1 to push
addi $t1, $zero, 4    # Data 2 to push

# 3. PUSH $t0 TO STACK
sw $t0, 0($sp)        # Store 7 at memory address 15
subi $sp, $sp, 1      # Decrement stack pointer to 14

# 4. PUSH $t1 TO STACK
sw $t1, 0($sp)        # Store 4 at memory address 14
subi $sp, $sp, 1      # Decrement stack pointer to 13

# 5. CLEAR ORIGINAL REGISTERS (To prove the pop works)
addi $t0, $zero, 0    # Wipe $t0
addi $t1, $zero, 0    # Wipe $t1

# 6. POP INTO $t2 (LIFO: Last In, First Out -> Should get 4)
addi $sp, $sp, 1      # Increment stack pointer to 14
lw $t2, 0($sp)        # Load the 4 into $t2

# 7. POP INTO $t3 (Should get 7)
addi $sp, $sp, 1      # Increment stack pointer to 15
lw $t3, 0($sp)        # Load the 7 into $t3

# 8. HALT
j 13                  # Infinite loop at instruction 13 to end program