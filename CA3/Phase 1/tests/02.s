# Test Case 2: Probe -2048 vs -1 + Zero-Extend & LUI
addi $8, $0, -1        # Expected: $8  = 0xFFFFFFFF (-1)
nop 5
addi $9, $0, -2048     # Expected: $9  = 0xFFFFF800 (-2048)
nop 5
ori  $10, $0, 0xFFFF   # Expected: $10 = 0x0000FFFF (65535) - must Zero-Extend
nop 5
andi $11, $8, 0xFFFF   # Expected: $11 = 0x0000FFFF (65535) - must Zero-Extend
nop 5
xori $12, $8, 0xFFFF   # Expected: $12 = 0xFFFF0000 (-65536) - must Zero-Extend
nop 5
lui  $13, 0x8000       # Expected: $13 = 0x80000000 (-2147483648) - imm << 16
nop 5
ori  $14, $13, 0x0004  # Expected: $14 = 0x80000004 (-2147483644)
nop 5
halt