# Test Case 9: R-Type ALU (including ADD) & Signed vs Unsigned Comparisons
addi $8, $0, 10        # Expected: $8  = 0x0000000A (10)
nop 5
addi $9, $0, 3         # Expected: $9  = 0x00000003 (3)
nop 5
addi $10, $0, -5       # Expected: $10 = 0xFFFFFFFB (-5)
nop 5
add  $11, $8, $9       # Expected: $11 = 0x0000000D (13) - checks R-type ADD (rs + rt)
nop 5
sub  $12, $8, $9       # Expected: $12 = 0x00000007 (7)  - checks operand order (rs - rt)
nop 5
slt  $13, $10, $8      # Expected: $13 = 0x00000001 (1)  - signed: -5 < 10 is true
nop 5
sltu $14, $10, $8      # Expected: $14 = 0x00000000 (0)  - unsigned: 0xFFFFFFFB < 10 is false
nop 5
slti $15, $10, 0       # Expected: $15 = 0x00000001 (1)  - signed: -5 < 0 is true
nop 5
sltiu $16, $8, -1      # Expected: $16 = 0x00000001 (1)  - unsigned: 10 < 0xFFFFFFFF is true
nop 5
and  $17, $8, $9       # Expected: $17 = 0x00000002 (2)
nop 5
or   $18, $8, $9       # Expected: $18 = 0x0000000B (11)
nop 5
xor  $19, $8, $9       # Expected: $19 = 0x00000009 (9)
nop 5
nor  $20, $0, $0       # Expected: $20 = 0xFFFFFFFF (-1)
nop 5
halt