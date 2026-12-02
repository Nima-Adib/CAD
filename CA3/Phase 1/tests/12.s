# Test Case 12: Conditional Branches (beq & bne)
addi $8,  $0, 5            # $8  = 5
nop 5
addi $9,  $0, 5            # $9  = 5
nop 5
addi $10, $0, 9            # $10 = 9
nop 5

# 1. beq TAKEN (forward) -> skips poison ($11)
beq  $8, $9, beq_taken_ok
nop 5
addi $11, $0, 0x1111       # Poison: should stay 0x00000000
nop 5
beq_taken_ok:
addi $12, $0, 1            # Expected: $12 = 0x00000001
nop 5

# 2. beq NOT TAKEN -> must NOT skip $13
beq  $8, $10, beq_not_taken_fail
nop 5
addi $13, $0, 2            # Expected: $13 = 0x00000002
nop 5
beq_not_taken_fail:

# 3. bne TAKEN (forward) -> skips poison ($14)
bne  $8, $10, bne_taken_ok
nop 5
addi $14, $0, 0x2222       # Poison: should stay 0x00000000
nop 5
bne_taken_ok:
addi $15, $0, 3            # Expected: $15 = 0x00000003
nop 5

# 4. bne NOT TAKEN -> must NOT skip $16
bne  $8, $9, bne_not_taken_fail
nop 5
addi $16, $0, 4            # Expected: $16 = 0x00000004
nop 5
bne_not_taken_fail:

# 5. Backward branch check (signed negative branch offset: counts $17 from 0 -> 2)
addi $17, $0, 0            # $17 = 0
nop 5
addi $18, $0, 2            # $18 = 2 (loop limit)
nop 5
loop:
addi $17, $17, 1           # $17++
nop 5
bne  $17, $18, loop        # Loops once ($17=1 != 2), exits when $17 == 2
nop 5
halt