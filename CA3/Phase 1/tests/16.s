# Test Case 16: Control Hazard Flushing (No nops after taken branch/jump)
addi $8,  $0, 5            # $8 = 5
addi $9,  $0, 5            # $9 = 5
addi $10, $0, 9            # $10 = 9
nop 5

# 1. Taken beq with NO nop after it -> $11 MUST stay 0 (if IF/ID isn't flushed, $11 becomes 1!)
beq  $8, $9, tc16_beq
addi $11, $0, 1            # Must be FLUSHED
addi $12, $0, 2            # Must be FLUSHED
tc16_beq:
addi $13, $0, 10           # Expected: $13 = 10
nop 5

# 2. Taken bne with NO nop after it -> $14 MUST stay 0
bne  $8, $10, tc16_bne
addi $14, $0, 3            # Must be FLUSHED
addi $15, $0, 4            # Must be FLUSHED
tc16_bne:
addi $16, $0, 20           # Expected: $16 = 20
nop 5

# 3. Unconditional j with NO nop after it -> $17 MUST stay 0
j    tc16_j
addi $17, $0, 5            # Must be FLUSHED
addi $18, $0, 6            # Must be FLUSHED
tc16_j:
addi $19, $0, 30           # Expected: $19 = 30
nop 5

# 4. jal & jr with NO nop after them -> $20 and $22 MUST stay 0
jal  tc16_func
addi $20, $0, 7            # Must be FLUSHED on call (and NOT re-executed on return!)
addi $23, $0, 40           # Expected: $23 = 40 (return target)
j    tc16_done
nop 5

tc16_func:
addi $21, $0, 50           # Expected: $21 = 50
jr   $31
addi $22, $0, 8            # Must be FLUSHED on jr

tc16_done:
halt