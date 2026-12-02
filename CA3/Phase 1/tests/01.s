# Test Case 1: ADDI, Sign Extension & $zero protection
addi $13, $0, -2048    # Expected: $13 = 0xFFFFF800 (-2048)
nop 5
addi $0, $0, 55        # Expected: $0  = 0x00000000 (0)
nop 5
addi $8, $0, -2048     # Expected: $8  = 0xFFFFF800 (-2048)
nop 5
addi $9, $0, 2048      # Expected: $9  = 0x00000800 (2048)
nop 5
addi $10, $0, -32768   # Expected: $10 = 0xFFFF8000 (-32768)
nop 5
addi $11, $0, 32767    # Expected: $11 = 0x00007FFF (32767)
nop 5
addi $12, $8, 48       # Expected: $12 = 0xFFFFF830 (-2000)
nop 5
halt