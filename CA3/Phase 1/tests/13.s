# Test Case 13: Unconditional Jump (j)
j    step1                 # Forward jump -> skips poison ($8)
nop 5
addi $8, $0, 0x1111        # Poison: should stay 0x00000000
nop 5

step2:
addi $10, $0, 2            # Expected: $10 = 0x00000002 (reached via backward jump)
nop 5
j    done                  # Forward jump to halt -> skips poison ($11)
nop 5
addi $11, $0, 0x2222       # Poison: should stay 0x00000000
nop 5

step1:
addi $9, $0, 1             # Expected: $9 = 0x00000001 (reached via 1st forward jump)
nop 5
j    step2                 # Backward jump to step2
nop 5

done:
halt