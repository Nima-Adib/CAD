# Test Case 10: Shift Instructions (sll, srl, sra, sllv, srlv, srav)
addi $8, $0, -16       # $8  = 0xFFFFFFF0 (-16, MSB = 1)
nop 5
addi $9, $0, 2         # $9  = 0x00000002 (variable shift amount = 2)
nop 5
sll  $10, $8, 4        # Expected: $10 = 0xFFFFFF00 (logical left shift by shamt=4)
nop 5
srl  $11, $8, 4        # Expected: $11 = 0x0FFFFFFF (logical right shift by shamt=4 -> 0-fill)
nop 5
sra  $12, $8, 4        # Expected: $12 = 0xFFFFFFFF (arithmetic right shift by shamt=4 -> sign-fill)
nop 5
sllv $13, $8, $9       # Expected: $13 = 0xFFFFFFC0 (logical left shift by $9=2)
nop 5
srlv $14, $8, $9       # Expected: $14 = 0x3FFFFFFC (logical right shift by $9=2 -> 0-fill)
nop 5
srav $15, $8, $9       # Expected: $15 = 0xFFFFFFFC (arithmetic right shift by $9=2 -> sign-fill)
nop 5
halt