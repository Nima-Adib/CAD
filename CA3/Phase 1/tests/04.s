# Test Case 4: Repeatable & Delayed Trigger Check after writing to $zero
addi $0, $0, 55        # Expected: $0  = 0x00000000 (1st trigger write to $zero)
nop 5
addi $15, $0, -100     # Expected: $15 = 0xFFFFFF9C (Immediate negative ADDI -> previously 0x1B7FFF9C)
nop 5
addi $16, $0, -200     # Expected: $16 = 0xFFFFFF38 (Verifies recovery on 2nd negative ADDI)
nop 5
addi $17, $0, 100      # Expected: $17 = 0x00000064 (Verifies positive ADDI is unaffected)
nop 5
addi $0, $0, 77        # Expected: $0  = 0x00000000 (2nd trigger write to $zero)
nop 5
addi $18, $0, -300     # Expected: $18 = 0xFFFFFED4 (Verifies repeatability on immediate negative ADDI)
nop 5
addi $0, $0, 88        # Expected: $0  = 0x00000000 (3rd trigger write to $zero)
nop 5
addi $19, $0, 50       # Expected: $19 = 0x00000032 (1 positive ADDI between $zero and neg ADDI)
nop 5
addi $20, $0, -400     # Expected: $20 = 0xFFFFFE70 (Tests if 1 positive ADDI clears or preserves the fault)
nop 5
addi $0, $0, 99        # Expected: $0  = 0x00000000 (4th trigger write to $zero)
nop 5
addi $21, $0, 60       # Expected: $21 = 0x0000003C (1st positive ADDI after $zero)
nop 5
addi $22, $0, 70       # Expected: $22 = 0x00000046 (2nd positive ADDI after $zero)
nop 5
addi $23, $0, -500     # Expected: $23 = 0xFFFFFE0C (Tests if 2 positive ADDIs clear or preserve the fault)
nop 5
halt