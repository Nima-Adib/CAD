# Test Case 7: LUI Shift-Left-16 vs. Sign-Extension Check
lui  $8, 0x1234        # Expected: $8 = 0x12340000 (imm[15] = 0 -> if buggy, gives 0x00001234)
nop 5
lui  $9, 0x8000        # Expected: $9 = 0x80000000 (imm[15] = 1 -> if buggy, gives 0xFFFF8000)
nop 5
halt